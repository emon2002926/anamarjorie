/// What the user chose during onboarding, kept in memory until sign-up.
///
/// The onboarding controller is disposed when the app moves to sign-in, so
/// the selection is handed over here instead of living on the controller.
abstract final class OnboardingDraft {
  static int? regionId;
  static List<String> childNames = const [];

  static void clear() {
    regionId = null;
    childNames = const [];
  }
}
