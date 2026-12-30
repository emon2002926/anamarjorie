import 'strings_base.dart';

class MoreStrings {
  MoreStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      // More screen
      'more_title': 'Profile',
      'more_plan': '{plan} plan',
      'more_section_diary': 'Your diary',
      'more_region': 'Region',
      'more_children': 'Children',
      'more_children_add': 'Add',
      'more_section_account': 'Account',
      'more_change_password': 'Change password',
      'more_section_help': 'Help',
      'more_delete_account': 'Delete account',
      'more_about_us': 'About us',
      'more_terms': 'Terms & conditions',
      'more_privacy': 'Privacy policy',
      'more_faqs': 'FAQ',
      'more_log_out': 'Log out',
      'log_out_title': 'Log out?',
      'log_out_body': 'You will need your email and password to sign in again.',
      'log_out_unsent':
          'Some notes could not be saved yet. They stay on this phone and are saved the next time you sign in here.',
      // Region
      'region_title': 'Region',
      'region_load_failed': 'Could not load regions. Tap to retry.',
      'region_choose_warning': 'Please choose a region.',
      'region_updated': 'Region updated to {region}.',
      // Saving button
      // Profile update
      'profile_title': 'Personal details',
      'profile_name_label': 'Name',
      'profile_name_hint': 'Your name',
      'profile_address_label': 'Address',
      'profile_address_hint': 'Optional',
      'profile_choose_image': 'Change photo',
      'profile_name_warning': 'Please enter your name.',
      'profile_updated': 'Your details are saved.',
      'profile_photo_updated': 'Your photo is updated.',
      // Change password
      'password_title': 'Change password',
      'password_old': 'Current password',
      'password_new': 'New password',
      'password_retype': 'Repeat new password',
      'password_enter_current': 'Please enter your current password.',
      'password_mismatch':
          'Use the same new password twice, with at least 8 characters.',
      'password_changed': 'Password changed.',
      // Delete account dialog
      'delete_title': 'Delete your account?',
      'delete_message':
          'Your diary, photos, videos and recordings will be removed for good. Enter your password to confirm.',
      'delete_password_hint': 'Password',
      'delete_enter_password': 'Please enter your password.',
      'delete_wrong_password': 'That password is not correct.',
      'delete_done': 'Your account has been deleted.',
      // FAQs
      'faqs_title': 'FAQ',
      'faqs_empty': 'No questions yet.',
      // Legal
      'legal_load_failed': 'Could not load this page. Tap to retry.',
      'legal_last_updated': 'Last Updated: {date}',
      'legal_about_title': 'About us',
      'legal_terms_title': 'Terms & conditions',
      'legal_privacy_title': 'Privacy policy',
      // Subscription
      'storage_title': 'Storage',
      'storage_used': '{used} of {total} used',
      'storage_left': '{left} free',
      'storage_nearly':
          'You have used {n}% of your storage. {left} are still free.',
      'storage_too_little':
          'This does not fit any more: only {left} of your storage are free.',
      'storage_full':
          'Your storage is full. You can still write, but not add files.',
      'sub_title': 'Subscription',
      'sub_current_plan': 'Current plan',
      'sub_plans': 'Choose a plan',
      'sub_per_child':
          'Photos, videos and recordings count for each child, every day.',
      'sub_monthly': 'Monthly',
      'sub_yearly': 'Yearly',
      'sub_save': 'Save {n}%',
      'sub_see_plans': 'See plans',
      'sub_recommended': 'Recommended',
      'sub_continue': 'Continue with {plan}',
      'sub_is_current': 'This is your plan',
      'sub_switch': 'Switch to {plan}',
      'sub_switched': 'You are now on the {plan} plan.',
      'sub_test_note': 'Test phase: switching is free, nothing is charged.',
      'sub_not_available':
          'Plans cannot be changed yet. You have not been charged.',
      'sub_terms_of_service': 'Terms of Service',
      'sub_privacy_policy': 'Privacy Policy',
      'sub_basic_features': 'Basic diary features',
      'sub_active': 'Active',
      'sub_billed_every': 'Billed every {interval}',
      'sub_interval_month': 'month',
      'sub_interval_year': 'year',
    },
    'es': {
      'more_title': 'Perfil',
      'more_plan': 'Plan {plan}',
      'more_section_diary': 'Tu diario',
      'more_region': 'Región',
      'more_children': 'Hijos',
      'more_children_add': 'Añadir',
      'more_section_account': 'Cuenta',
      'more_change_password': 'Cambiar contraseña',
      'more_section_help': 'Ayuda',
      'more_delete_account': 'Eliminar cuenta',
      'more_about_us': 'Sobre nosotros',
      'more_terms': 'Términos y condiciones',
      'more_privacy': 'Política de privacidad',
      'more_faqs': 'Preguntas frecuentes',
      'more_log_out': 'Cerrar sesión',
      'log_out_title': '¿Cerrar sesión?',
      'log_out_body':
          'Necesitarás tu correo y tu contraseña para volver a entrar.',
      'log_out_unsent':
          'Algunas notas aún no se han guardado. Se quedan en este teléfono y se guardarán cuando vuelvas a entrar aquí.',
      'region_title': 'Región',
      'region_load_failed':
          'No pudimos cargar las regiones. Toca para reintentar.',
      'region_choose_warning': 'Por favor, elige una región.',
      'region_updated': 'Región actualizada a {region}.',
      'profile_title': 'Datos personales',
      'profile_name_label': 'Nombre',
      'profile_name_hint': 'Tu nombre',
      'profile_address_label': 'Dirección',
      'profile_address_hint': 'Opcional',
      'profile_choose_image': 'Cambiar foto',
      'profile_name_warning': 'Por favor, escribe tu nombre.',
      'profile_updated': 'Tus datos están guardados.',
      'profile_photo_updated': 'Tu foto está actualizada.',
      'password_title': 'Cambiar contraseña',
      'password_old': 'Contraseña actual',
      'password_new': 'Nueva contraseña',
      'password_retype': 'Repite la nueva contraseña',
      'password_enter_current': 'Por favor, escribe tu contraseña actual.',
      'password_mismatch':
          'Escribe la misma contraseña nueva dos veces, con al menos 8 caracteres.',
      'password_changed': 'Contraseña cambiada.',
      'delete_title': '¿Eliminar tu cuenta?',
      'delete_message':
          'Tu diario, fotos, videos y grabaciones se eliminarán para siempre. Escribe tu contraseña para confirmar.',
      'delete_password_hint': 'Contraseña',
      'delete_enter_password': 'Por favor, escribe tu contraseña.',
      'delete_wrong_password': 'La contraseña no es correcta.',
      'delete_done': 'Tu cuenta ha sido eliminada.',
      'faqs_title': 'Preguntas frecuentes',
      'faqs_empty': 'Aún no hay preguntas.',
      'legal_load_failed':
          'No pudimos cargar esta página. Toca para reintentar.',
      'legal_last_updated': 'Última actualización: {date}',
      'legal_about_title': 'Sobre nosotros',
      'legal_terms_title': 'Términos y condiciones',
      'legal_privacy_title': 'Política de privacidad',
      'storage_title': 'Almacenamiento',
      'storage_used': '{used} de {total} usados',
      'storage_left': '{left} libres',
      'storage_nearly':
          'Has usado el {n} % de tu almacenamiento. Quedan {left} libres.',
      'storage_too_little':
          'Esto ya no cabe: solo quedan {left} libres en tu almacenamiento.',
      'storage_full':
          'Tu almacenamiento está lleno. Puedes seguir escribiendo, pero no añadir archivos.',
      'sub_title': 'Suscripción',
      'sub_current_plan': 'Plan actual',
      'sub_plans': 'Elige un plan',
      'sub_per_child':
          'Las fotos, los videos y las grabaciones cuentan por hijo y por día.',
      'sub_monthly': 'Mensual',
      'sub_yearly': 'Anual',
      'sub_save': 'Ahorra {n} %',
      'sub_see_plans': 'Ver planes',
      'sub_recommended': 'Recomendado',
      'sub_continue': 'Continuar con {plan}',
      'sub_is_current': 'Este es tu plan',
      'sub_switch': 'Cambiar a {plan}',
      'sub_switched': 'Ahora tienes el plan {plan}.',
      'sub_test_note': 'Fase de prueba: cambiar es gratis, no se cobra nada.',
      'sub_not_available':
          'Aún no se puede cambiar de plan. No se te ha cobrado nada.',
      'sub_terms_of_service': 'Términos del servicio',
      'sub_privacy_policy': 'Política de privacidad',
      'sub_basic_features': 'Funciones básicas del diario',
      'sub_active': 'Activo',
      'sub_billed_every': 'Se cobra cada {interval}',
      'sub_interval_month': 'mes',
      'sub_interval_year': 'año',
    },
  };
}
