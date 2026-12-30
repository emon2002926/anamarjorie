import 'strings_base.dart';

class HomeStrings {
  HomeStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'hello': 'Hello',
      'hello_name': 'Hello, {name}',
      'my_children': 'My Children',
      'manage': 'Manage',
      'add_child': 'Add Child',
      'premium_title': 'Unlock more with {plan}',
      'premium_body':
          'More photos, videos, audio and storage to capture their journey.',
      'premium_button': 'Upgrade Plan',
    },
    'es': {
      'hello': 'Hola',
      'hello_name': 'Hola, {name}',
      'my_children': 'Mis hijos',
      'manage': 'Gestionar',
      'add_child': 'Añadir hijo',
      'premium_title': 'Descubre más con {plan}',
      'premium_body':
          'Más fotos, videos, audio y espacio para guardar cada paso de su camino.',
      'premium_button': 'Mejorar plan',
    },
  };
}
