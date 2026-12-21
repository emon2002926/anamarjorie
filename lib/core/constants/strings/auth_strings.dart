import 'strings_base.dart';

/// Texts for the auth feature (sign in/up, OTP, password reset, plans).
class AuthStrings {
  AuthStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      // Shared
      'email_address': 'Email Address',
      'email_hint': 'Rhebhek@gmail.com',
      'password': 'Password',
      'tagline': 'Memories That Last Forever',
      'attention': 'Attention',
      'err_invalid_email': 'Please enter a valid email address',
      'err_enter_password': 'Please enter your password',
      'err_enter_code': 'Please enter the 5-digit verification code',
      'err_password_min': 'Password must be at least 6 characters',
      'err_passwords_mismatch': 'Passwords do not match',
      'err_enter_name': 'Please enter your full name',
      'password_updated_title': 'Password Updated',
      'password_updated_msg': 'You can now sign in with your new password.',
      // Sign in
      'sign_in_title': 'Sign In',
      'sign_in_subtitle':
          'Welcome back. Your precious memories and heartfelt stories\nare waiting for you.',
      'sign_in_forgot_password': 'Forgot Password?',
      'sign_in_login': 'LOGIN',
      'sign_in_no_account': "Don't have an account? ",
      'sign_in_sign_up': 'Sign Up',
      // Sign up
      'sign_up_title': 'Create Your Legacy',
      'sign_up_subtitle':
          'Start your journey of meaningful actions and lasting good\ndeeds.',
      'sign_up_full_name': 'Full Name',
      'sign_up_name_hint': 'Enter Name',
      'sign_up_confirm_password': 'Confirm Password',
      'sign_up_terms':
          'By clicking the “Create Account” button, you accept the terms of the Privacy Policy.',
      'sign_up_create_account': 'CREATE ACCOUNT',
      'sign_up_have_account': 'Already have an account? ',
      'sign_up_sign_in': 'Sign In',
      // Forgot password
      'forgot_title': 'Forget Password',
      'forgot_subtitle':
          "Forgot your password? Don't worry. We'll help you get back\nto your precious memories.",
      'forgot_send_otp': 'SEND OTP',
      // OTP
      'otp_title': 'Enter Your OTP',
      'otp_subtitle_signup':
          "We've sent a verification code to your email. Enter it below to\nfinish creating your account.",
      'otp_subtitle_reset':
          "We've sent a verification code to your email. Enter it below to\ncontinue securely.",
      'otp_enter_code': 'Enter Code',
      'otp_confirm': 'CONFIRM',
      'otp_resend': 'Resend code',
      // Reset password
      'reset_title': 'Reset Your Password',
      'reset_subtitle':
          'Create a new password to keep your personal memories,\nletters, and stories safe.',
      'reset_retype_password': 'Re Type Password',
      'reset_confirm': 'CONFIRM',
      // Subscription
      'subscription_title': 'Subscription plans',
      'subscription_subtitle': 'Paid plans are currently unavailable.',
      'subscription_continue': 'CONTINUE',
      'subscription_best_value': 'Best value',
      'plan_free': 'Free',
      'plan_monthly': 'Monthly',
      'plan_yearly': 'Yearly',
      'interval_month': 'month',
      'interval_year': 'year',
      'feature_free_1': 'One diary page every day',
      'feature_free_2': '1 photo per day',
      'feature_free_3': 'Daily inspiration from your region',
      'feature_monthly_1': 'Up to 5 photos per day',
      'feature_monthly_2': 'Video and audio memories',
      'feature_monthly_3': 'Use your own photos as diary backgrounds',
      'feature_yearly_1': 'Everything in Monthly',
      'feature_yearly_2': 'Two months free compared to monthly',
    },
    'es': {
      // Shared
      'email_address': 'Correo electrónico',
      'email_hint': 'Rhebhek@gmail.com',
      'password': 'Contraseña',
      'tagline': 'Recuerdos que duran para siempre',
      'attention': 'Atención',
      'err_invalid_email': 'Por favor, ingresa un correo electrónico válido',
      'err_enter_password': 'Por favor, ingresa tu contraseña',
      'err_enter_code':
          'Por favor, ingresa el código de verificación de 5 dígitos',
      'err_password_min': 'La contraseña debe tener al menos 6 caracteres',
      'err_passwords_mismatch': 'Las contraseñas no coinciden',
      'err_enter_name': 'Por favor, ingresa tu nombre completo',
      'password_updated_title': 'Contraseña actualizada',
      'password_updated_msg':
          'Ya puedes iniciar sesión con tu nueva contraseña.',
      // Sign in
      'sign_in_title': 'Iniciar sesión',
      'sign_in_subtitle':
          'Qué alegría verte de nuevo. Tus preciados recuerdos y\nhistorias del corazón te esperan.',
      'sign_in_forgot_password': '¿Olvidaste tu contraseña?',
      'sign_in_login': 'INICIAR SESIÓN',
      'sign_in_no_account': '¿No tienes una cuenta? ',
      'sign_in_sign_up': 'Regístrate',
      // Sign up
      'sign_up_title': 'Crea tu legado',
      'sign_up_subtitle':
          'Comienza tu camino de acciones significativas y buenas\nobras duraderas.',
      'sign_up_full_name': 'Nombre completo',
      'sign_up_name_hint': 'Ingresa tu nombre',
      'sign_up_confirm_password': 'Confirmar contraseña',
      'sign_up_terms':
          'Al tocar el botón “Crear cuenta”, aceptas los términos de la Política de privacidad.',
      'sign_up_create_account': 'CREAR CUENTA',
      'sign_up_have_account': '¿Ya tienes una cuenta? ',
      'sign_up_sign_in': 'Inicia sesión',
      // Forgot password
      'forgot_title': 'Olvidé mi contraseña',
      'forgot_subtitle':
          '¿Olvidaste tu contraseña? No te preocupes. Te ayudaremos a volver\na tus preciados recuerdos.',
      'forgot_send_otp': 'ENVIAR CÓDIGO',
      // OTP
      'otp_title': 'Ingresa tu código',
      'otp_subtitle_signup':
          'Enviamos un código de verificación a tu correo. Ingrésalo abajo para\nterminar de crear tu cuenta.',
      'otp_subtitle_reset':
          'Enviamos un código de verificación a tu correo. Ingrésalo abajo para\ncontinuar de forma segura.',
      'otp_enter_code': 'Ingresa el código',
      'otp_confirm': 'CONFIRMAR',
      'otp_resend': 'Reenviar código',
      // Reset password
      'reset_title': 'Restablece tu contraseña',
      'reset_subtitle':
          'Crea una nueva contraseña para mantener a salvo tus recuerdos,\ncartas e historias.',
      'reset_retype_password': 'Repite la contraseña',
      'reset_confirm': 'CONFIRMAR',
      // Subscription
      'subscription_title': 'Planes de suscripción',
      'subscription_subtitle':
          'Los planes de pago no están disponibles por ahora.',
      'subscription_continue': 'CONTINUAR',
      'subscription_best_value': 'Mejor valor',
      'plan_free': 'Gratis',
      'plan_monthly': 'Mensual',
      'plan_yearly': 'Anual',
      'interval_month': 'mes',
      'interval_year': 'año',
      'feature_free_1': 'Una página de diario cada día',
      'feature_free_2': '1 foto por día',
      'feature_free_3': 'Inspiración diaria de tu región',
      'feature_monthly_1': 'Hasta 5 fotos por día',
      'feature_monthly_2': 'Recuerdos en video y audio',
      'feature_monthly_3': 'Usa tus propias fotos como fondos del diario',
      'feature_yearly_1': 'Todo lo del plan Mensual',
      'feature_yearly_2': 'Dos meses gratis en comparación con el plan mensual',
    },
  };
}
