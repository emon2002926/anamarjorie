import 'strings_base.dart';

/// Texts shared by several features (buttons, generic errors, language picker).
class CommonStrings {
  CommonStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'pull': 'Pull to refresh',
      'release': 'Release to refresh',
      'refreshing': 'Refreshing…',
      'refresh_failed': 'Couldn’t load all updates.',
      'language': 'Language',
      'language_subtitle': 'Choose the app language',
      'english': 'English',
      'spanish': 'Español',
      'cancel': 'Cancel',
      'ok': 'OK',
      'save': 'Save',
      'delete': 'Delete',
      'retry': 'Try again',
      'loading': 'Loading...',
    },
    'es': {
      'pull': 'Desliza para actualizar',
      'release': 'Suelta para actualizar',
      'refreshing': 'Actualizando…',
      'refresh_failed': 'No se pudo actualizar todo.',
      'language': 'Idioma',
      'language_subtitle': 'Elige el idioma de la aplicación',
      'english': 'English',
      'spanish': 'Español',
      'cancel': 'Cancelar',
      'ok': 'Aceptar',
      'save': 'Guardar',
      'delete': 'Eliminar',
      'retry': 'Intentar de nuevo',
      'loading': 'Cargando...',
    },
  };
}
