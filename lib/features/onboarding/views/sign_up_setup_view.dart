import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/onboarding_controller.dart';
import '../widgets/child_name_step.dart';
import '../widgets/continent_step.dart';

/// The two steps shown before the Sign Up form: pick a continent, then enter
/// the children's names. Back moves to the previous step, then to Sign In.
class SignUpSetupView extends GetView<OnboardingController> {
  const SignUpSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (!controller.previousStep()) Get.back();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: PageView(
          controller: controller.pageController,
          onPageChanged: controller.onPageChanged,
          children: const [ContinentStep(), ChildNameStep()],
        ),
      ),
    );
  }
}
