import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../widgets/welcome_step.dart';

/// First-launch screen: the Welcome artwork. GET STARTED goes to Sign In; the
/// continent and child-name steps come later, when the user taps Sign Up
/// (see [SignUpSetupView]).
class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: WelcomeStep(),
    );
  }
}
