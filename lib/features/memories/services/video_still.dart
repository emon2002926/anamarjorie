import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../core/util/storage_service.dart';
import '../../../core/widgets/image/diary_image_cache.dart';

/// The first picture of a saved video and how long it is.
class VideoStill {
  const VideoStill({required this.picture, required this.length});

  /// A JPEG.
  final Uint8List picture;
  final Duration length;

  /// Answered by the phone itself (MainActivity.kt / AppDelegate.swift), which
  /// reads only the parts of the file it needs. A video player would download
  /// most of the video to show the same.
  static const _phone = MethodChannel('anamarjorie/video_still');

  /// Longest side, enough for the biggest print on the photo line.
  static const _pixels = 800;

  @visibleForTesting
  static Future<VideoStill?> Function(String url)? testLoader;

  /// Null when it can't be read, e.g. without a connection. Read once, then
  /// kept with the diary's photos until the user signs out.
  static Future<VideoStill?> of(String url) async {
    if (testLoader case final load?) return load(url);
    if (url.isEmpty) return null;
    final key = DiaryImageCache.key(StorageService.accountId, url);
    if (await _kept(key) case final still?) return still;
    try {
      final answer = await _phone.invokeMapMethod<String, Object?>('read', {
        'url': url,
        'pixels': _pixels,
      });
      if (answer case {
        'picture': final Uint8List picture,
        'length': final int milliseconds,
      }) {
        await _keep(key, picture, milliseconds);
        return VideoStill(
          picture: picture,
          length: Duration(milliseconds: milliseconds),
        );
      }
    } catch (_) {
      // The video is still there to play, only without its picture.
    }
    return null;
  }

  static Future<VideoStill?> _kept(String key) async {
    try {
      final files = DiaryImageCache.files;
      final picture = await files.getFileFromCache('$key.still');
      final length = await files.getFileFromCache('$key.length');
      if (picture == null || length == null) return null;
      return VideoStill(
        picture: await picture.file.readAsBytes(),
        length: Duration(
          milliseconds: int.parse(await length.file.readAsString()),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> _keep(String key, Uint8List picture, int length) async {
    try {
      final files = DiaryImageCache.files;
      final number = utf8.encode('$length');
      await files.putFile('$key.still', picture, fileExtension: 'jpg');
      await files.putFile('$key.length', number, fileExtension: 'txt');
    } catch (_) {
      // Read again next time.
    }
  }
}
