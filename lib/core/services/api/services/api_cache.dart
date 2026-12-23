import 'package:get_storage/get_storage.dart';

/// The last answer of the GET requests that ask for it, kept on this phone so
/// their pages can still be shown without a connection. Cleared on logout.
abstract final class ApiCache {
  /// Apart from the main box: this one is bigger and can always be rebuilt.
  static const _name = 'api_cache';
  static const _order = '_order';
  static const _maxEntries = 60;

  static final _box = GetStorage(_name);

  static Future<void> init() => GetStorage.init(_name);

  static Object? read(String key) => _box.read<Object>(key);

  static void write(String key, Object? data) {
    final order = [...?_box.read<List<dynamic>>(_order)]
      ..remove(key)
      ..add(key);
    while (order.length > _maxEntries) {
      _box.remove('${order.removeAt(0)}');
    }
    _box.write(_order, order);
    _box.write(key, data);
  }

  static Future<void> clear() => _box.erase();
}
