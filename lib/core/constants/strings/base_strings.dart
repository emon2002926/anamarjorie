import 'strings_base.dart';

class BaseStrings {
  BaseStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'tab_home': 'Home',
      'tab_favorite': 'Favorite',
      'tab_memories': 'Memories',
      'tab_more': 'More',
    },
    'es': {
      'tab_home': 'Inicio',
      'tab_favorite': 'Favoritos',
      'tab_memories': 'Recuerdos',
      'tab_more': 'Más',
    },
  };
}
