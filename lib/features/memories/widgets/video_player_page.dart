import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../core/constants/strings/common_strings.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/util/screen_size.dart';
import 'audio_player_tile.dart' show pauseVoiceMemories;
import 'audio_recorder_sheet.dart' show formatAudioDuration;
import 'photo_viewer.dart' show ViewerTop;

/// Plays a saved video over the whole screen, starting right away. [bar] is shown
/// above it, beside the button that closes it.
Future<void> showVideo(BuildContext context, String url, {Widget? bar}) {
  pauseVoiceMemories();
  return showDialog<void>(
    context: context,
    // Black up to the edges; the controls keep clear of the notch themselves.
    useSafeArea: false,
    builder: (_) => Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: VideoPlayerPage(url: url, bar: bar),
    ),
  );
}

class VideoPlayerPage extends StatefulWidget {
  const VideoPlayerPage({super.key, required this.url, this.bar});

  final String url;
  final Widget? bar;

  @visibleForTesting
  static VideoPlayerController Function(Uri url)? testController;

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late VideoPlayerController _video;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  void _open() {
    final uri = Uri.parse(widget.url);
    final video =
        VideoPlayerPage.testController?.call(uri) ??
        VideoPlayerController.networkUrl(uri);
    _video = video;
    _start(video);
  }

  Future<void> _start(VideoPlayerController video) async {
    try {
      await video.initialize();
      if (mounted && video == _video) await video.play();
    } catch (_) {
      if (mounted && video == _video) setState(() => _failed = true);
    }
  }

  void _retry() {
    _video.dispose();
    setState(() {
      _failed = false;
      _open();
    });
  }

  Future<void> _togglePlay(VideoPlayerValue value) async {
    if (value.isPlaying) return _video.pause();
    if (value.position >= value.duration) await _video.seekTo(Duration.zero);
    await _video.play();
  }

  @override
  void dispose() {
    _video.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ValueListenableBuilder<VideoPlayerValue>(
          key: ObjectKey(_video),
          valueListenable: _video,
          builder: (context, value, _) {
            if (_failed || value.hasError) return _error(context);
            if (!value.isInitialized) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }
            return _player(context, value);
          },
        ),
        ViewerTop(bar: widget.bar),
      ],
    );
  }

  Widget _player(BuildContext context, VideoPlayerValue value) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _togglePlay(value),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: value.aspectRatio,
              child: VideoPlayer(_video),
            ),
          ),
          if (value.isBuffering)
            const Center(child: CircularProgressIndicator(color: Colors.white))
          else if (!value.isPlaying)
            Center(
              child: CircleAvatar(
                radius: context.w(32),
                backgroundColor: Colors.black54,
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: context.sp(40),
                ),
              ),
            ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.all(context.w(16)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    VideoProgressIndicator(
                      _video,
                      allowScrubbing: true,
                      // Also what answers to the finger: at least 44 high.
                      padding: EdgeInsets.symmetric(
                        vertical: math.max(context.h(12), 20),
                      ),
                      colors: const VideoProgressColors(
                        playedColor: Colors.white,
                        bufferedColor: Colors.white38,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                    Text(
                      '${formatAudioDuration(value.position)} / '
                      '${formatAudioDuration(value.duration)}',
                      style: TextStyle(
                        fontSize: context.sp(12),
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _error(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          MemoriesStrings.get('video_failed'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: context.sp(14), color: Colors.white),
        ),
        TextButton(
          onPressed: _retry,
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          child: Text(CommonStrings.get('retry')),
        ),
      ],
    ),
  );
}
