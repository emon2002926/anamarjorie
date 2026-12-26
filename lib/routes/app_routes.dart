/// Named GetX routes across the application.
abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String signIn = '/auth/sign-in';
  static const String signUp = '/auth/sign-up';

  /// Continent + child-name steps shown before the Sign Up form.
  static const String signUpSetup = '/auth/sign-up-setup';
  static const String forgotPassword = '/auth/forgot-password';
  static const String otp = '/auth/otp';
  static const String resetPassword = '/auth/reset-password';
  static const String subscription = '/auth/subscription';
  static const String home = '/home';
  static const String dailyInspiration = '/daily-inspiration';
  static const String memories = '/memories';
  static const String memoryDetail = '/memory-detail';
  static const String profileUpdate = '/more/profile-update';
  static const String yourChildren = '/more/your-children';
  static const String childInfo = '/more/child-info';
  static const String changePassword = '/more/change-password';
  static const String selectContinental = '/more/select-continental';
  static const String subscriptionPricing = '/more/subscription-pricing';
  static const String aboutUs = '/more/about-us';
  static const String termsConditions = '/more/terms-conditions';
  static const String privacyPolicy = '/more/privacy-policy';
  static const String faqs = '/more/faqs';
}
