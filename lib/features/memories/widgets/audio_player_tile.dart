import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/util/screen_size.dart';
import 'audio_recorder_sheet.dart' show formatAudioDuration;

/// Which audio tile is playing right now, so starting one pauses the other.
final ValueNotifier<int?> _nowPlaying = ValueNotifier<int?>(null);

/// Stops the voice memory that is playing, e.g. when a video starts.
void pauseVoiceMemories() => _nowPlaying.value = null;

/// Fixed bar heights (0..1) for the decorative waveform: bursts with short
/// pauses, like someone talking.
const List<double> _wave = [
  ...[.28, .58, .71, .54, .76, .48, .56, .64, .61, .69, .71, .49, .26, .19],
  ...[.25, .46, .46, .39, .90, .65, .54, .77, 1, .87, .58, .74, .57, .41],
  ...[.27, .30, .27, .44, .38, .42, .66, .69, .48, .80, .87, .78, .46, .70],
  ...[.52, .50, .28, .26, .17, .26],
];

/// A saved voice memory, written on the page in the same ink as the note:
/// play / pause, a waveform that fills as it plays and its length. Holding it
/// asks to remove it.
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
    final started = _playing || _position > Duration.zero;
    final shown = started ? _position : _duration;
    final ink = AppColors.textPrimary.withValues(alpha: 0.85);
    return Semantics(
      label: MemoriesStrings.get('detail_audio'),
      onLongPressHint: MemoriesStrings.get('remove_confirm'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggle,
        onLongPress: widget.onRemove,
        child: Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.w(340)),
            child: Row(
              children: [
                _playButton(context),
                SizedBox(width: context.w(12)),
                Expanded(
                  child: _failed
                      ? Text(
                          MemoriesStrings.get('audio_could_not_play'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(14),
                            color: AppColors.error,
                          ),
                        )
                      : CustomPaint(
                          size: Size.fromHeight(context.h(34)),
                          painter: _WavePainter(
                            played: started ? progress : 1,
                            ink: ink,
                          ),
                        ),
                ),
                SizedBox(width: context.w(12)),
                Text(
                  // Unknown until the recording has loaded.
                  shown == null ? '–:––' : formatAudioDuration(shown),
                  style: TextStyle(
                    fontFamily: AppFonts.diary,
                    fontSize: context.sp(18),
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _playButton(BuildContext context) => InkWell(
    key: const Key('audio_play_button'),
    onTap: _toggle,
    customBorder: const CircleBorder(),
    child: Container(
      width: context.w(38),
      height: context.w(38),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary,
      ),
      child: _loading
          ? Padding(
              padding: EdgeInsets.all(context.w(9)),
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Icon(
              _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: context.sp(23),
            ),
    ),
  );
}

/// Draws [_wave] over the whole width; what is still to come is lighter.
class _WavePainter extends CustomPainter {
  const _WavePainter({required this.played, required this.ink});

  /// 0..1
  final double played;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / _wave.length;
    final bar = Paint()
      ..strokeWidth = math.min(step / 2, 2.4)
      ..strokeCap = StrokeCap.round;
    for (final (i, height) in _wave.indexed) {
      bar.color = i / _wave.length < played ? ink : AppColors.primaryLight;
      final half = Offset(0, size.height * height / 2);
      final middle = Offset(step * (i + 0.5), size.height / 2);
      canvas.drawLine(middle - half, middle + half, bar);
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.played != played;
}
