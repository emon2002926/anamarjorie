import 'strings_base.dart';

/// Texts for the auth feature (sign in/up, OTP, password reset, plans).
class AuthStrings {
  AuthStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      // Shared
      'email_address': 'Email',
      'email_hint': 'name@example.com',
      'password': 'Password',
      'tagline': 'Memories That Last Forever',
      'err_invalid_email': 'Please enter a valid email address.',
      'err_enter_password': 'Please enter your password.',
      'err_enter_code': 'Please enter the 5-digit code.',
      'err_password_min': 'Use at least 8 characters for your password.',
      'err_passwords_mismatch': 'The two passwords are not the same.',
      'err_enter_name': 'Please enter your name.',
      'password_updated_msg': 'Password updated. You can sign in with it now.',
      // Sign in
      'sign_in_title': 'Welcome back',
      'sign_in_subtitle': 'Your memories are waiting for you.',
      'sign_in_forgot_password': 'Forgot password?',
      'sign_in_login': 'Sign in',
      'sign_in_no_account': 'New here? ',
      'sign_in_sign_up': 'Create an account',
      // Sign up
      'sign_up_title': 'Create your diary',
      'sign_up_subtitle': 'A private place for your precious moments.',
      'sign_up_full_name': 'Your name',
      'sign_up_name_hint': 'Name',
      'sign_up_confirm_password': 'Repeat password',
      'sign_up_terms':
          'By tapping “Create account”, you accept the terms of the Privacy Policy.',
      'sign_up_create_account': 'Create account',
      'sign_up_have_account': 'Already have an account? ',
      'sign_up_sign_in': 'Sign in',
      // Forgot password
      'forgot_title': 'Forgot your password?',
      'forgot_subtitle': 'Enter your email and we’ll send you a 5-digit code.',
      'forgot_send_otp': 'Send code',
      // OTP
      'otp_title': 'Check your email',
      'otp_subtitle_signup':
          'We sent you a 5-digit code. Enter it to finish creating your account.',
      'otp_subtitle_reset':
          'We sent you a 5-digit code. Enter it to choose a new password.',
      'otp_enter_code': '5-digit code',
      'otp_confirm': 'Confirm',
      'otp_resend': 'Send a new code',
      // Reset password
      'reset_title': 'Choose a new password',
      'reset_subtitle': 'Use at least 8 characters.',
      'reset_retype_password': 'Repeat password',
      'reset_confirm': 'Save password',
      // Subscription
      'subscription_title': 'Subscription plans',
      'subscription_subtitle': 'Paid plans are currently unavailable.',
      'subscription_continue': 'Continue',
      'subscription_best_value': 'Best value',
      'plan_free': 'Free',
      'plan_monthly': 'Monthly',
      'plan_yearly': 'Yearly',
      'plan_standard': 'Standard',
      'plan_premium': 'Premium',
      'plan_pro': 'Pro',
      'interval_month': 'month',
      'interval_year': 'year',
      'feature_free_1': 'One diary page every day',
      'feature_free_2': '1 photo per day',
      'feature_free_3': 'Daily inspiration from your region',
      'feature_free_4': '1 voice recording per day',
      'feature_monthly_1': 'Up to 5 photos per day',
      'feature_monthly_2': '1 video and 1 voice recording per day',
      'feature_yearly_1': 'Everything in Monthly',
      'feature_yearly_2': 'Two months free compared to monthly',
      'plan_photo_one': '1 photo per day',
      'plan_photo_many': 'Up to {n} photos per day',
      'plan_video_one': '1 video per day',
      'plan_video_many': 'Up to {n} videos per day',
      'plan_audio_one': '1 voice recording per day',
      'plan_audio_many': 'Up to {n} voice recordings per day',
    },
    'es': {
      // Shared
      'email_address': 'Correo electrónico',
      'email_hint': 'nombre@ejemplo.com',
      'password': 'Contraseña',
      'tagline': 'Recuerdos que duran para siempre',
      'err_invalid_email': 'Escribe un correo electrónico válido.',
      'err_enter_password': 'Escribe tu contraseña.',
      'err_enter_code': 'Escribe el código de 5 dígitos.',
      'err_password_min': 'Usa al menos 8 caracteres en tu contraseña.',
      'err_passwords_mismatch': 'Las dos contraseñas no son iguales.',
      'err_enter_name': 'Escribe tu nombre.',
      'password_updated_msg':
          'Contraseña actualizada. Ya puedes iniciar sesión con ella.',
      // Sign in
      'sign_in_title': 'Qué alegría verte',
      'sign_in_subtitle': 'Tus recuerdos te esperan.',
      'sign_in_forgot_password': '¿La olvidaste?',
      'sign_in_login': 'Iniciar sesión',
      'sign_in_no_account': '¿Primera vez aquí? ',
      'sign_in_sign_up': 'Crea una cuenta',
      // Sign up
      'sign_up_title': 'Crea tu diario',
      'sign_up_subtitle': 'Un lugar privado para tus momentos.',
      'sign_up_full_name': 'Tu nombre',
      'sign_up_name_hint': 'Nombre',
      'sign_up_confirm_password': 'Repite la contraseña',
      'sign_up_terms':
          'Al tocar “Crear cuenta”, aceptas los términos de la Política de privacidad.',
      'sign_up_create_account': 'Crear cuenta',
      'sign_up_have_account': '¿Ya tienes una cuenta? ',
      'sign_up_sign_in': 'Inicia sesión',
      // Forgot password
      'forgot_title': '¿Olvidaste tu contraseña?',
      'forgot_subtitle':
          'Escribe tu correo y te enviaremos un código de 5 dígitos.',
      'forgot_send_otp': 'Enviar código',
      // OTP
      'otp_title': 'Revisa tu correo',
      'otp_subtitle_signup':
          'Te enviamos un código de 5 dígitos. Escríbelo para terminar de crear tu cuenta.',
      'otp_subtitle_reset':
          'Te enviamos un código de 5 dígitos. Escríbelo para elegir una nueva contraseña.',
      'otp_enter_code': 'Código de 5 dígitos',
      'otp_confirm': 'Confirmar',
      'otp_resend': 'Enviar otro código',
      // Reset password
      'reset_title': 'Elige una nueva contraseña',
      'reset_subtitle': 'Usa al menos 8 caracteres.',
      'reset_retype_password': 'Repite la contraseña',
      'reset_confirm': 'Guardar contraseña',
      // Subscription
      'subscription_title': 'Planes de suscripción',
      'subscription_subtitle':
          'Los planes de pago no están disponibles por ahora.',
      'subscription_continue': 'Continuar',
      'subscription_best_value': 'Mejor valor',
      'plan_free': 'Gratis',
      'plan_monthly': 'Mensual',
      'plan_yearly': 'Anual',
      'plan_standard': 'Estándar',
      'plan_premium': 'Premium',
      'plan_pro': 'Pro',
      'interval_month': 'mes',
      'interval_year': 'año',
      'feature_free_1': 'Una página de diario cada día',
      'feature_free_2': '1 foto por día',
      'feature_free_3': 'Inspiración diaria de tu región',
      'feature_free_4': '1 grabación de voz por día',
      'feature_monthly_1': 'Hasta 5 fotos por día',
      'feature_monthly_2': '1 video y 1 grabación de voz por día',
      'feature_yearly_1': 'Todo lo del plan Mensual',
      'feature_yearly_2': 'Dos meses gratis en comparación con el plan mensual',
      'plan_photo_one': '1 foto por día',
      'plan_photo_many': 'Hasta {n} fotos por día',
      'plan_video_one': '1 video por día',
      'plan_video_many': 'Hasta {n} videos por día',
      'plan_audio_one': '1 grabación de voz por día',
      'plan_audio_many': 'Hasta {n} grabaciones de voz por día',
    },
  };
}
