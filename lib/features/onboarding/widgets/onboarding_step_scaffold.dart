import 'package:flutter/material.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';

/// Shared warm-cream layout for form-based onboarding steps.
class OnboardingStepScaffold extends StatelessWidget {
  const OnboardingStepScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.buttonLabel,
    required this.onButtonPressed,
    this.topRightArtAsset,
  });

  final String title;
  final String subtitle;
  final Widget body;
  final String buttonLabel;
  final VoidCallback onButtonPressed;

  /// Optional botanical art image asset rendered in the top-right corner.
  final String? topRightArtAsset;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Stack(
        children: [
          if (topRightArtAsset != null)
            Positioned(
              top: 0,
              right: 0,
              child: IgnorePointer(
                child: Image.asset(
                  topRightArtAsset!,
                  width: context.w(120),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.maxContentWidth),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.w(24)),
                  child: Column(
                    children: [
                      SizedBox(height: context.h(96)),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: context.sp(26),
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          height: 1.25,
                        ),
                      ),
                      SizedBox(height: context.h(12)),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: context.sp(14),
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                      SizedBox(height: context.h(32)),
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
          ),
        ],
      ),
    );
  }
}
