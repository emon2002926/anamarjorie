import 'strings_base.dart';

class HomeStrings {
  HomeStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'hello': 'Hello',
      'hello_name': 'Hello, {name}',
      'open_today': 'Open today’s page',
      'write_today': 'Write today’s page',
      'my_memories': 'My memories',
      'see_all': 'See all',
      'no_memories': 'No memories yet. Write today’s page to start your diary.',
      'day_written': '{date}, written',
      'day_empty': '{date}, nothing written',
    },
    'es': {
      'hello': 'Hola',
      'hello_name': 'Hola, {name}',
      'open_today': 'Abrir la página de hoy',
      'write_today': 'Escribir la página de hoy',
      'my_memories': 'Mis recuerdos',
      'see_all': 'Ver todos',
      'no_memories':
          'Aún no hay recuerdos. Escribe la página de hoy para empezar tu diario.',
      'day_written': '{date}, escrito',
      'day_empty': '{date}, sin escribir',
    },
  };
}
