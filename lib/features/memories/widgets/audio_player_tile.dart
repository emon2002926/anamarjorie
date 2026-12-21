import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/strings/memories_strings.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/util/screen_size.dart';
import 'audio_recorder_sheet.dart' show formatAudioDuration;

/// Which audio tile is playing right now, so starting one pauses the other.
final ValueNotifier<int?> _nowPlaying = ValueNotifier<int?>(null);

/// Fixed bar heights (0..1) for the decorative waveform.
const List<double> _wave = [
  .35,
  .6,
  .45,
  .8,
  .5,
  .3,
  .7,
  .95,
  .55,
  .4,
  .75,
  .6,
  .35,
  .85,
  .5,
  .3,
  .65,
  .9,
  .45,
  .7,
  .4,
  .55,
];

/// A saved voice memory: play / pause, a waveform that fills as it plays,
/// the duration and a mute toggle.
class AudioPlayerTile extends StatefulWidget {
  const AudioPlayerTile({
    super.key,
    required this.id,
    required this.url,
    this.onLongPress,
  });

  final int id;
  final String url;
  final VoidCallback? onLongPress;

  @override
  State<AudioPlayerTile> createState() => _AudioPlayerTileState();
}

class _AudioPlayerTileState extends State<AudioPlayerTile> {
  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription<dynamic>> _subs = [];
  Duration _position = Duration.zero;
  Duration? _duration;
  bool _playing = false;
  bool _loading = false;
  bool _failed = false;
  bool _loaded = false;
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    _subs
      ..add(
        _player.positionStream.listen(
          (p) => mounted ? setState(() => _position = p) : null,
        ),
      )
      ..add(
        _player.durationStream.listen(
          (d) => mounted ? setState(() => _duration = d) : null,
        ),
      )
      ..add(
        _player.playerStateStream.listen((state) async {
          if (!mounted) return;
          if (state.processingState == ProcessingState.completed) {
            await _player.pause();
            await _player.seek(Duration.zero);
            if (_nowPlaying.value == widget.id) _nowPlaying.value = null;
          }
          if (mounted)
            setState(
              () => _playing =
                  state.playing &&
                  state.processingState != ProcessingState.completed,
            );
        }),
      );
    _nowPlaying.addListener(_onOtherStarted);
  }

  void _onOtherStarted() {
    if (_nowPlaying.value != widget.id && _playing) _player.pause();
  }

  Future<void> _toggle() async {
    if (_loading) return;
    if (_playing) {
      await _player.pause();
      return;
    }
    try {
      if (!_loaded) {
        setState(() {
          _loading = true;
          _failed = false;
        });
        await _player.setUrl(widget.url);
        _loaded = true;
      }
      _nowPlaying.value = widget.id;
      unawaited(_player.play());
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleMute() async {
    setState(() => _muted = !_muted);
    await _player.setVolume(_muted ? 0 : 1);
  }

  @override
  void dispose() {
    _nowPlaying.removeListener(_onOtherStarted);
    if (_nowPlaying.value == widget.id) _nowPlaying.value = null;
    for (final sub in _subs) {
      sub.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = _duration ?? Duration.zero;
    final progress = total.inMilliseconds == 0
        ? 0.0
        : (_position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    final shown = _playing || _position > Duration.zero ? _position : total;
    return GestureDetector(
      onLongPress: widget.onLongPress,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.w(8),
          vertical: context.h(7),
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF1EEEC),
          borderRadius: BorderRadius.circular(context.w(22)),
        ),
        child: Row(
          children: [
            InkWell(
              key: const Key('audio_play_button'),
              onTap: _toggle,
              customBorder: const CircleBorder(),
              child: Container(
                width: context.w(32),
                height: context.w(32),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryLight,
                ),
                child: _loading
                    ? Padding(
                        padding: EdgeInsets.all(context.w(8)),
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        _playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: context.sp(20),
                      ),
              ),
            ),
            SizedBox(width: context.w(8)),
            Expanded(
              child: SizedBox(
                height: context.h(22),
                child: _failed
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          MemoriesStrings.get('audio_could_not_play'),
                          style: TextStyle(
                            fontSize: context.sp(11),
                            color: AppColors.error,
                          ),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          for (var i = 0; i < _wave.length; i++)
                            Container(
                              width: context.w(2),
                              height: context.h(22) * _wave[i],
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(1),
                                color: i / _wave.length < progress
                                    ? AppColors.primary
                                    : AppColors.textSecondary.withValues(
                                        alpha: 0.55,
                                      ),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            SizedBox(width: context.w(8)),
            Text(
              formatAudioDuration(shown),
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: context.sp(10.5),
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(width: context.w(6)),
            InkWell(
              key: const Key('audio_mute_button'),
              onTap: _toggleMute,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: EdgeInsets.all(context.w(2)),
                child: Icon(
                  _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  size: context.sp(20),
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
