import 'strings_base.dart';

class BaseStrings {
  BaseStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'tab_home': 'Home',
      'tab_favorite': 'Favorites',
      'tab_gallery': 'Gallery',
      'tab_profile': 'Profile',
      'offline': 'Can’t connect. Showing your saved pages.',
    },
    'es': {
      'tab_home': 'Inicio',
      'tab_favorite': 'Favoritos',
      'tab_gallery': 'Galería',
      'tab_profile': 'Perfil',
      'offline': 'Sin conexión. Mostrando tus páginas guardadas.',
    },
  };
}
