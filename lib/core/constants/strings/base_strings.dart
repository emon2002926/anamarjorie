import 'strings_base.dart';

class BaseStrings {
  BaseStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'tab_home': 'Home',
      'tab_favorite': 'Favorites',
      'tab_memories': 'Memories',
      'tab_profile': 'Profile',
      'write_today': 'Write today’s page',
      'offline': 'Can’t connect. Showing your saved pages.',
    },
    'es': {
      'tab_home': 'Inicio',
      'tab_favorite': 'Favoritos',
      'tab_memories': 'Recuerdos',
      'tab_profile': 'Perfil',
      'write_today': 'Escribir la página de hoy',
      'offline': 'Sin conexión. Mostrando tus páginas guardadas.',
    },
  };
}
