import 'strings_base.dart';

class FavoriteStrings {
  FavoriteStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'favorite_remove': 'Remove from favorites',
      'favorite_add': 'Add to favorites',
      'favorite_title': 'Favorites',
      'favorite_inspiration': 'Inspiration',
      'favorite_load_failed': 'Could not load favorites. Pull to retry.',
      'favorite_empty': 'Tap the heart on a memory to keep it here.',
      'favorite_close': 'CLOSE',
    },
    'es': {
      'favorite_remove': 'Quitar de favoritos',
      'favorite_add': 'Añadir a favoritos',
      'favorite_title': 'Favoritos',
      'favorite_inspiration': 'Inspiración',
      'favorite_load_failed':
          'No pudimos cargar tus favoritos. Desliza hacia abajo para reintentar.',
      'favorite_empty': 'Toca el corazón en un recuerdo para guardarlo aquí.',
      'favorite_close': 'CERRAR',
    },
  };
}
