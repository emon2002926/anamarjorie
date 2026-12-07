import 'package:get/get.dart';

import '../controllers/onboarding_controller.dart';

class OnboardingBinding {
  OnboardingBinding._();

  static void dependencies() {
    Get.lazyPut<OnboardingController>(
      () => OnboardingController(),
      fenix: true,
    );
  }
}
