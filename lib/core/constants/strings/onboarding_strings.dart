import 'strings_base.dart';

class OnboardingStrings {
  OnboardingStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'welcome_get_started': 'Get started',
      'step': 'Step {n} of {total}',
      'continent_title': 'Choose your region',
      'continent_subtitle':
          'It sets the pictures on your diary pages. You can change it later.',
      'continent_continue': 'Continue',
      'continent_error':
          'Could not load the regions. Check your connection and try again.',
      'continent_retry': 'Try again',
      'child_title': 'What’s your child’s name?',
      'child_subtitle': 'Add one or more children, or do it later.',
      'child_continue': 'Continue',
      'child_hint_first': 'Child’s name',
      'child_hint_other': 'Name of child {number}',
      'child_add': 'Add another child',
    },
    'es': {
      'welcome_get_started': 'Comenzar',
      'step': 'Paso {n} de {total}',
      'continent_title': 'Elige tu región',
      'continent_subtitle':
          'Define las imágenes de las páginas de tu diario. Puedes cambiarla después.',
      'continent_continue': 'Continuar',
      'continent_error':
          'No pudimos cargar las regiones. Revisa tu conexión e inténtalo de nuevo.',
      'continent_retry': 'Intentar de nuevo',
      'child_title': '¿Cómo se llama tu hijo o hija?',
      'child_subtitle': 'Añade uno o más hijos, o hazlo más tarde.',
      'child_continue': 'Continuar',
      'child_hint_first': 'Nombre',
      'child_hint_other': 'Nombre {number}',
      'child_add': 'Añadir otro',
    },
  };
}
