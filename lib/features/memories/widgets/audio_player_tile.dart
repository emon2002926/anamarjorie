import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/strings/memories_strings.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/util/screen_size.dart';
import 'audio_recorder_sheet.dart' show formatAudioDuration;
import 'remove_badge.dart';

/// Which audio tile is playing right now, so starting one pauses the other.
final ValueNotifier<int?> _nowPlaying = ValueNotifier<int?>(null);

/// Stops the voice memory that is playing, e.g. when a video starts.
void pauseVoiceMemories() => _nowPlaying.value = null;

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

/// A saved voice memory: play / pause, a waveform that fills as it plays, its
/// length, a mute toggle and the ✕ that removes it.
class AudioPlayerTile extends StatefulWidget {
  const AudioPlayerTile({
    super.key,
    required this.id,
    required this.url,
    required this.onRemove,
  });

  final int id;
  final String url;
  final VoidCallback onRemove;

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
          if (mounted) {
            setState(
              () => _playing =
                  state.playing &&
                  state.processingState != ProcessingState.completed,
            );
          }
        }),
      );
    _nowPlaying.addListener(_onOtherStarted);
    _open().catchError((_) {
      // No connection yet: the play button tries again and shows a problem.
    });
  }

  Future<void>? _opening;

  /// Loads the recording once, so its length is there before it is played.
  Future<void> _open() => _opening ??= _setUrl();

  Future<void> _setUrl() async {
    if (widget.url.isEmpty) throw const FormatException('No recording');
    try {
      await _player.setUrl(widget.url);
    } catch (_) {
      _opening = null;
      rethrow;
    }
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
      setState(() {
        _loading = true;
        _failed = false;
      });
      await _open();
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
    final shown = _playing || _position > Duration.zero ? _position : _duration;
    return GestureDetector(
      onLongPress: widget.onRemove,
      child: Container(
        padding: EdgeInsets.only(left: context.w(6)),
        decoration: BoxDecoration(
          color: AppColors.tint,
          borderRadius: BorderRadius.circular(context.w(24)),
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
                  color: AppColors.primary,
                ),
                child: _loading
                    ? Padding(
                        padding: EdgeInsets.all(context.w(7)),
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
                        size: context.sp(18),
                      ),
              ),
            ),
            SizedBox(width: context.w(8)),
            Expanded(
              child: SizedBox(
                height: context.h(18),
                child: _failed
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          MemoriesStrings.get('audio_could_not_play'),
                          style: TextStyle(
                            fontSize: context.sp(13),
                            color: AppColors.error,
                          ),
                        ),
                      )
                    : Row(
                        children: [
                          for (var i = 0; i < _wave.length; i++)
                            // Shares the room there is, also with big text.
                            Expanded(
                              child: Center(
                                child: Container(
                                  width: context.w(2),
                                  height: context.h(18) * _wave[i],
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(1),
                                    color: i / _wave.length < progress
                                        ? AppColors.primary
                                        : AppColors.primaryLight,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            SizedBox(width: context.w(8)),
            Text(
              // Unknown until the recording has loaded.
              shown == null ? '–:––' : formatAudioDuration(shown),
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(width: context.w(4)),
            InkWell(
              key: const Key('audio_mute_button'),
              onTap: _toggleMute,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: EdgeInsets.all(context.w(5)),
                child: Icon(
                  _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  size: context.sp(18),
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            RemoveBadge(onTap: widget.onRemove),
          ],
        ),
      ),
    );
  }
}
