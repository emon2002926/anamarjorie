import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../services/api/services/api_cache.dart';
import '../widgets/image/diary_image_cache.dart';

class StorageService {
  static final _box = GetStorage();
  static const _tokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _langKey = 'app_lang_code';

  // Access Token
  static Future<void> saveToken(String accessToken) async {
    await _box.write(_tokenKey, accessToken);
  }

  static String? get accessToken => _box.read(_tokenKey);
  static bool get hasToken => accessToken != null && accessToken!.isNotEmpty;

  // Refresh Token
  static Future<void> saveRefreshToken(String refreshToken) async {
    await _box.write(_refreshTokenKey, refreshToken);
  }

  static String? get refreshToken => _box.read(_refreshTokenKey);

  /// Id of the signed-in account, read from the access token ('' when there is
  /// none).
  static String get accountId {
    final parts = (accessToken ?? '').split('.');
    if (parts.length != 3) return '';
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      return '${(jsonDecode(payload) as Map)['user_id'] ?? ''}';
    } catch (_) {
      return '';
    }
  }

  /// Values under this prefix survive a logout, e.g. text that could not be
  /// sent yet. Put [accountId] in the key, so no other account gets them.
  static const keepPrefix = 'keep:';

  // Free-form values owned by a feature (removed on logout, see [keepPrefix])
  static T? read<T>(String key) {
    final value = _box.read(key);
    return value is T ? value : null;
  }

  static Future<void> write(String key, Object value) => _box.write(key, value);

  static Future<void> remove(String key) => _box.remove(key);

  static List<String> keysWith(String prefix) => [
    for (final key in _box.getKeys<Iterable<String>>())
      if (key.startsWith(prefix)) key,
  ];

  // Clear methods
  static Future<void> clearToken() async {
    await _box.remove(_tokenKey);
    await _box.remove(_refreshTokenKey);
    await DiaryImageCache.clear();
  }

  /// Removes everything but the language and [keepPrefix] values.
  static Future<void> logout() async {
    await Future.wait([
      for (final key in _box.getKeys<Iterable<String>>().toList())
        if (key != _langKey && !key.startsWith(keepPrefix)) _box.remove(key),
    ]);
    await DiaryImageCache.clear();
    await ApiCache.clear();
  }
}
