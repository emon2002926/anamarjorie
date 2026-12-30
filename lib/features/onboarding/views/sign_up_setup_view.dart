import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/background/app_background.dart';
import '../controllers/onboarding_controller.dart';
import '../widgets/child_name_step.dart';
import '../widgets/continent_step.dart';

/// The two steps shown before the Sign Up form: pick a region, then enter the
/// children's names. Back moves to the previous step, then to Sign In.
class SignUpSetupView extends GetView<OnboardingController> {
  const SignUpSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => PopScope(
        // The first step can simply be closed, also with the iPhone back swipe.
        canPop: controller.currentPage.value == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.previousStep();
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: AppBackground(
            child: PageView(
              controller: controller.pageController,
              onPageChanged: controller.onPageChanged,
              children: const [ContinentStep(), ChildNameStep()],
            ),
          ),
        ),
      ),
    );
  }
}
