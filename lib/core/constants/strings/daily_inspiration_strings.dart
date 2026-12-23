import 'strings_base.dart';

class DailyInspirationStrings {
  DailyInspirationStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'empty': 'No inspiration to show yet.',
      'skip': 'Skip',
      'close': 'Close',
    },
    'es': {
      'empty': 'Aún no hay inspiración para mostrar.',
      'skip': 'Omitir',
      'close': 'Cerrar',
    },
  };
}
