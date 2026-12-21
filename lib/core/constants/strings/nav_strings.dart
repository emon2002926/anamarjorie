import 'strings_base.dart';

class NavStrings {
  NavStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'home': 'Home',
      'results': 'Results',
      'profile': 'Profile',
      'settings': 'Settings',
    },
    'es': {
      'home': 'Inicio',
      'results': 'Resultados',
      'profile': 'Perfil',
      'settings': 'Ajustes',
    },
  };
}
