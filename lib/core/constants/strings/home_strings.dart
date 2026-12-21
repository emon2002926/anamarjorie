import 'strings_base.dart';

class HomeStrings {
  HomeStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'hello': 'Hello,',
      'daily_inspiration': 'Daily Inspiration',
      'my_memories': 'My Memories',
      'loading_memories': 'Loading your memories…',
      'no_memories': "No memories yet. Tap here to write today's page.",
    },
    'es': {
      'hello': 'Hola,',
      'daily_inspiration': 'Inspiración del día',
      'my_memories': 'Mis recuerdos',
      'loading_memories': 'Cargando tus recuerdos…',
      'no_memories':
          'Aún no hay recuerdos. Toca aquí para escribir la página de hoy.',
    },
  };
}
