import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

/// How long a video on this phone is, before it is sent.
abstract final class VideoLength {
  @visibleForTesting
  static Future<Duration?> Function(File file)? testLoader;

  /// Null when it can't be read. The server looks too, so it is no reason to stop.
  static Future<Duration?> of(File file) async {
    if (testLoader case final load?) return load(file);
    final player = VideoPlayerController.file(file);
    try {
      await player.initialize().timeout(const Duration(seconds: 10));
      final length = player.value.duration;
      return length > Duration.zero ? length : null;
    } catch (_) {
      return null;
    } finally {
      await player.dispose();
    }
  }
}
