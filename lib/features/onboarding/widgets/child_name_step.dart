import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/onboarding_strings.dart';
import '../controllers/onboarding_controller.dart';
import 'onboarding_step_scaffold.dart';

/// Second sign-up step: the names of one or more children, or none.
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
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < controller.childNameControllers.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == controller.childNameControllers.length - 1
                        ? context.h(8)
                        : context.h(12),
                  ),
                  child: TextField(
                    controller: controller.childNameControllers[i],
                    textCapitalization: TextCapitalization.words,
                    style: TextStyle(
                      fontSize: context.sp(16.5),
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: i == 0
                          ? OnboardingStrings.get('child_hint_first')
                          : OnboardingStrings.get('child_hint_other', {
                              'number': '${i + 1}',
                            }),
                      hintStyle: TextStyle(
                        fontSize: context.sp(16.5),
                        color: AppColors.textHint,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: context.w(16),
                        vertical: context.h(16),
                      ),
                      suffixIcon: controller.childNameControllers.length > 1
                          ? IconButton(
                              onPressed: () => controller.removeChildField(i),
                              icon: Icon(
                                Icons.close,
                                size: context.sp(18),
                                color: AppColors.textHint,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              TextButton.icon(
                onPressed: controller.addChildField,
                icon: const Icon(Icons.add_rounded),
                label: Text(OnboardingStrings.get('child_add')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
