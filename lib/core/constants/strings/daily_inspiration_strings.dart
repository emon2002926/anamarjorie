import 'strings_base.dart';

class DailyInspirationStrings {
  DailyInspirationStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'empty': 'No inspiration to show yet.',
      'load_failed': 'Could not load the inspiration.',
      'today': 'Today',
    },
    'es': {
      'empty': 'Aún no hay inspiración para mostrar.',
      'load_failed': 'No pudimos cargar la inspiración.',
      'today': 'Hoy',
    },
  };
}
