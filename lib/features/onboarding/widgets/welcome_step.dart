import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../controllers/onboarding_controller.dart';

/// First onboarding screen using the full-bleed Welcome1 artwork asset.
class WelcomeStep extends GetView<OnboardingController> {
  const WelcomeStep({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/Welcome1.png',
          fit: BoxFit.cover,
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.maxContentWidth),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  context.w(24),
                  0,
                  context.w(24),
                  context.h(24),
                ),
                child: AppPrimaryButton(
                  label: 'GET STARTED',
                  onPressed: controller.nextPage,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
