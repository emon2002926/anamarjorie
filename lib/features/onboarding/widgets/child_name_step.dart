import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/onboarding_strings.dart';
import '../controllers/onboarding_controller.dart';
import 'onboarding_step_scaffold.dart';

/// Second sign-up step: the name of the first child, or none yet.
class ChildNameStep extends GetView<OnboardingController> {
  const ChildNameStep({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingStepScaffold(
      step: 2,
      onBack: controller.previousStep,
      title: OnboardingStrings.get('child_title'),
      subtitle: OnboardingStrings.get('child_subtitle'),
      buttonLabel: OnboardingStrings.get('child_continue'),
      onButtonPressed: controller.nextPage,
      body: SingleChildScrollView(
        child: TextField(
          controller: controller.childNameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => controller.nextPage(),
          style: TextStyle(
            fontSize: context.sp(16.5),
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: OnboardingStrings.get('child_hint_first'),
            hintStyle: TextStyle(
              fontSize: context.sp(16.5),
              color: AppColors.textHint,
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: context.w(16),
              vertical: context.h(16),
            ),
          ),
        ),
      ),
    );
  }
}
