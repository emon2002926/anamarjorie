import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Makes videos smaller before they are sent. A phone films up to 400 MB a
/// minute; in 720p a minute takes about 25 MB and looks the same on a phone.
abstract final class VideoShrinker {
  /// Answered by MainActivity.kt / AppDelegate.swift.
  static const _phone = MethodChannel('anamarjorie/video_shrinker');

  /// Bits a second. Three minutes stay well under the 100 MB that can be sent.
  static const _bitrate = 3200000;

  /// Up to this it is not worth the wait and the loss of quality.
  static const _smallEnough = 4500000;

  @visibleForTesting
  static Future<File> Function(File file, Duration? length)? testLoader;

  /// [file] itself when it is small already, or can't be made smaller.
  static Future<File> shrink(File file, Duration? length) async {
    if (testLoader case final load?) return load(file, length);
    try {
      final size = await file.length();
      final seconds = (length?.inMilliseconds ?? 0) / 1000;
      if (seconds > 0 && size * 8 / seconds <= _smallEnough) return file;
      final folder = await getTemporaryDirectory();
      final smaller = File(
        '${folder.path}/video_${DateTime.now().microsecondsSinceEpoch}.mp4',
      );
      final worked = await _phone.invokeMethod<bool>('shrink', {
        'from': file.path,
        'to': smaller.path,
        'bitrate': _bitrate,
      });
      if (worked == true && await smaller.length() < size) return smaller;
      if (await smaller.exists()) await smaller.delete();
    } catch (_) {
      // Sent as it is.
    }
    return file;
  }
}
