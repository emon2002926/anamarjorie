import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import 'step_header.dart';

/// Shared warm-cream layout for the sign-up steps before the form.
class OnboardingStepScaffold extends StatelessWidget {
  const OnboardingStepScaffold({
    super.key,
    required this.step,
    required this.onBack,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.buttonLabel,
    required this.onButtonPressed,
  });

  final int step;
  final VoidCallback onBack;
  final String title;
  final String subtitle;
  final Widget body;
  final String buttonLabel;
  final VoidCallback onButtonPressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.w(24)),
            child: Column(
              children: [
                StepHeader(step: step, onBack: onBack),
                SizedBox(height: context.h(36)),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFonts.title,
                    fontSize: context.sp(27),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: context.h(10)),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: context.sp(15.5),
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                SizedBox(height: context.h(28)),
                Expanded(child: body),
                Padding(
                  padding: EdgeInsets.only(
                    bottom: context.h(24),
                    top: context.h(12),
                  ),
                  child: AppPrimaryButton(
                    label: buttonLabel,
                    onPressed: onButtonPressed,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
