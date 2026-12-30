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
      'discard_title': 'Leave without saving?',
      'discard_message': 'Your changes will be lost.',
      'discard': 'Leave',
      'keep_editing': 'Keep editing',
      'session_expired': 'Please sign in again.',
      'loading': 'Loading...',
      'no_internet': 'No internet connection. Please check your network.',
      'network_error': 'Network error. Please try again.',
      'timed_out': 'Request timed out. Please try again.',
      'something_wrong': 'Something went wrong. Please try again.',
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
      'discard_title': '¿Salir sin guardar?',
      'discard_message': 'Se perderán los cambios.',
      'discard': 'Salir',
      'keep_editing': 'Seguir editando',
      'session_expired': 'Vuelve a iniciar sesión.',
      'loading': 'Cargando...',
      'no_internet': 'Sin conexión a internet. Revisa tu red.',
      'network_error': 'Error de red. Inténtalo de nuevo.',
      'timed_out': 'La solicitud tardó demasiado. Inténtalo de nuevo.',
      'something_wrong': 'Algo salió mal. Inténtalo de nuevo.',
    },
  };
}
