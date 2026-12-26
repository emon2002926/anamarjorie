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
      'my_children': 'My Children',
      'manage': 'Manage',
      'add_child': 'Add Child',
      'premium_title': 'Unlock more with {plan}',
      'premium_body':
          'More photos and videos every day to capture their journey.',
      'premium_button': 'Upgrade Plan',
      'day_written': '{date}, written',
      'day_empty': '{date}, nothing written',
    },
    'es': {
      'hello': 'Hola',
      'hello_name': 'Hola, {name}',
      'open_today': 'Abrir la página de hoy',
      'write_today': 'Escribir la página de hoy',
      'my_children': 'Mis hijos',
      'manage': 'Gestionar',
      'add_child': 'Añadir hijo',
      'premium_title': 'Descubre más con {plan}',
      'premium_body':
          'Más fotos y videos cada día para guardar cada paso de su camino.',
      'premium_button': 'Mejorar plan',
      'day_written': '{date}, escrito',
      'day_empty': '{date}, sin escribir',
    },
  };
}
