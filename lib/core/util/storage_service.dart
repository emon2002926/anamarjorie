import 'package:get_storage/get_storage.dart';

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

  // Free-form values owned by a feature (all removed on logout)
  static T? read<T>(String key) {
    final value = _box.read(key);
    return value is T ? value : null;
  }

  static Future<void> write(String key, Object value) => _box.write(key, value);

  // Clear methods
  static Future<void> clearToken() async {
    await _box.remove(_tokenKey);
    await _box.remove(_refreshTokenKey);
    await DiaryImageCache.clear();
  }

  static Future<void> logout() async {
    // Keep language preference across logout.
    final lang = _box.read(_langKey);
    await _box.erase();
    await DiaryImageCache.clear();
    if (lang != null) {
      await _box.write(_langKey, lang);
    }
  }
}
