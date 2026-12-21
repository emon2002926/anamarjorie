import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Use a separate cache for diary images. A late download from an old session
/// must never satisfy a request after another account signs in.
abstract final class DiaryImageCache {
  @visibleForTesting
  static BaseCacheManager? testCache;

  static BaseCacheManager get files => testCache ?? _files;

  static final _files = CacheManager(
    Config(
      'diaryImages',
      stalePeriod: const Duration(days: 7),
      maxNrOfCacheObjects: 180,
    ),
  );

  static String key(String? session, String url) =>
      sha256.convert(utf8.encode('${session ?? ''}\n$url')).toString();

  static Future<void> clear() async {
    imageCache.clear();
    imageCache.clearLiveImages();
    try {
      await files.emptyCache();
    } catch (_) {
      // A missing or unavailable cache must not block account sign-out.
    }
  }
}
