import 'package:flutter/material.dart';

import '../services/video_still.dart';

/// Builds with the first picture of the video at [url]: null while it is read,
/// and when it can't be.
class VideoStillBuilder extends StatefulWidget {
  const VideoStillBuilder({
    super.key,
    required this.url,
    required this.builder,
  });

  final String url;
  final Widget Function(BuildContext context, VideoStill? still) builder;

  @override
  State<VideoStillBuilder> createState() => _VideoStillBuilderState();
}

class _VideoStillBuilderState extends State<VideoStillBuilder> {
  late final Future<VideoStill?> _still = VideoStill.of(widget.url);

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _still,
    builder: (context, snapshot) => widget.builder(context, snapshot.data),
  );
}
