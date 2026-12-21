import 'strings_base.dart';

class OnboardingStrings {
  OnboardingStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'welcome_get_started': 'GET STARTED',
      'continent_title': 'Select Your Continent',
      'continent_subtitle':
          'Choose a region to inspire your daily diary pages.',
      'continent_continue': 'CONTINUE',
      'continent_error':
          'Could not load the regions.\nCheck your connection and try again.',
      'continent_retry': 'Try again',
      'child_title': 'Enter Your Child’s Name',
      'child_subtitle':
          'Let’s get to know your little one! Enter your child’s name to\npersonalize their experience.',
      'child_continue': 'CONTINUE',
      'child_hint_first': "Eleanor's Journal",
      'child_hint_other': "Child {number}'s Journal",
      'child_add': '+ Add Child',
    },
    'es': {
      'welcome_get_started': 'COMENZAR',
      'continent_title': 'Elige tu continente',
      'continent_subtitle':
          'Elige una región que inspire las páginas de tu diario diario.',
      'continent_continue': 'CONTINUAR',
      'continent_error':
          'No pudimos cargar las regiones.\nRevisa tu conexión e inténtalo de nuevo.',
      'continent_retry': 'Intentar de nuevo',
      'child_title': 'Escribe el nombre de tu hijo/a',
      'child_subtitle':
          '¡Conozcamos a tu pequeño! Escribe el nombre de tu hijo/a para\npersonalizar su experiencia.',
      'child_continue': 'CONTINUAR',
      'child_hint_first': 'El diario de Elena',
      'child_hint_other': 'El diario del hijo/a {number}',
      'child_add': '+ Agregar hijo/a',
    },
  };
}
