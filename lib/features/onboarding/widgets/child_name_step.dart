import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/onboarding_strings.dart';
import '../controllers/onboarding_controller.dart';
import 'onboarding_step_scaffold.dart';

/// Third onboarding step for entering one or more child names.
class ChildNameStep extends GetView<OnboardingController> {
  const ChildNameStep({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingStepScaffold(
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
                      fontFamily: 'Georgia',
                      fontSize: context.sp(15),
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: i == 0
                          ? OnboardingStrings.get('child_hint_first')
                          : OnboardingStrings.get('child_hint_other', {
                              'number': '${i + 1}',
                            }),
                      hintStyle: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(15),
                        color: AppColors.textHint,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: context.w(16),
                        vertical: context.h(16),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(context.w(4)),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(context.w(4)),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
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
              TextButton(
                onPressed: controller.addChildField,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: context.h(4)),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  OnboardingStrings.get('child_add'),
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: context.sp(15),
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
