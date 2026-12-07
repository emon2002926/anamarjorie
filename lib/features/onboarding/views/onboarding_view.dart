import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/onboarding_controller.dart';
import '../widgets/child_name_step.dart';
import '../widgets/continent_step.dart';
import '../widgets/welcome_step.dart';

/// Stateless onboarding screen driven by [OnboardingController].
class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: PageView(
        controller: controller.pageController,
        onPageChanged: controller.onPageChanged,
        children: const [
          WelcomeStep(),
          ContinentStep(),
          ChildNameStep(),
        ],
      ),
    );
  }
}
