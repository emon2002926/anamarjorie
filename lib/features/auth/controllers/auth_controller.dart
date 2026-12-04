import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';

/// Subscription tier model for the post-signup upgrade step.
class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.title,
    required this.price,
    required this.features,
    required this.icon,
    required this.iconColor,
    this.badgeText,
  });

  final String id;
  final String title;
  final String price;
  final List<String> features;
  final IconData icon;
  final Color iconColor;
  final String? badgeText;
}

/// Manages authentication, password recovery, OTP, and plan selection state.
class AuthController extends GetxController {
  // Sign In
  final TextEditingController signInEmailController = TextEditingController();
  final TextEditingController signInPasswordController =
      TextEditingController();
  final RxBool obscureSignInPassword = true.obs;
  final RxString signInError = ''.obs;

  // Sign Up
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController signUpEmailController = TextEditingController();
  final TextEditingController signUpPasswordController =
      TextEditingController();
  final TextEditingController signUpConfirmPasswordController =
      TextEditingController();
  final RxBool obscureSignUpPassword = true.obs;
  final RxBool obscureSignUpConfirmPassword = true.obs;

  // Forgot Password & OTP
  final TextEditingController forgotEmailController = TextEditingController();
  final List<TextEditingController> otpControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  final List<FocusNode> otpFocusNodes = List.generate(5, (_) => FocusNode());

  // Reset Password
  final TextEditingController resetPasswordController = TextEditingController();
  final TextEditingController resetConfirmPasswordController =
      TextEditingController();
  final RxBool obscureResetPassword = true.obs;
  final RxBool obscureResetConfirmPassword = true.obs;

  // Subscription
  final List<SubscriptionPlan> plans = const [
    SubscriptionPlan(
      id: 'silver',
      title: 'Silver',
      price: '\$4.99',
      icon: Icons.star_rounded,
      iconColor: Color(0xFFE0B422),
      features: [
        '5 diary entries per month',
        '100 MB cloud storage',
      ],
    ),
    SubscriptionPlan(
      id: 'gold',
      title: 'Gold',
      price: '\$9.99',
      icon: Icons.emoji_events_rounded,
      iconColor: Color(0xFFE0A822),
      features: [
        '10 diary entries per month',
        '1 GB cloud storage',
      ],
    ),
    SubscriptionPlan(
      id: 'platinum',
      title: 'Platinum',
      price: '\$14.99',
      icon: Icons.workspace_premium_rounded,
      iconColor: Color(0xFFE5B82E),
      badgeText: 'Save \$9.99',
      features: [
        '30 diary entries per month',
        '30 GB cloud storage',
        'Full diary PDF export',
        'Premium customer support',
      ],
    ),
  ];

  final RxString selectedPlanId = 'platinum'.obs;

  void toggleSignInPasswordVisibility() =>
      obscureSignInPassword.value = !obscureSignInPassword.value;

  void toggleSignUpPasswordVisibility() =>
      obscureSignUpPassword.value = !obscureSignUpPassword.value;

  void toggleSignUpConfirmPasswordVisibility() =>
      obscureSignUpConfirmPassword.value = !obscureSignUpConfirmPassword.value;

  void toggleResetPasswordVisibility() =>
      obscureResetPassword.value = !obscureResetPassword.value;

  void toggleResetConfirmPasswordVisibility() =>
      obscureResetConfirmPassword.value = !obscureResetConfirmPassword.value;

  void signIn() {
    // final email = signInEmailController.text.trim();
    // final password = signInPasswordController.text;
    //
    // if (email.isEmpty || !email.contains('@')) {
    //   signInError.value = 'Please enter a valid email address';
    //   return;
    // }
    // if (password.length < 6) {
    //   signInError.value = 'Please enter correct password';
    //   return;
    // }
    //
    // signInError.value = '';
    Get.offAllNamed(AppRoutes.home);
  }

  void sendOtp() {
    final email = forgotEmailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showError('Please enter a valid email address');
      return;
    }
    Get.toNamed(AppRoutes.otp);
  }

  void onOtpDigitChanged(int index, String value) {
    if (value.isNotEmpty && index < otpFocusNodes.length - 1) {
      otpFocusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      otpFocusNodes[index - 1].requestFocus();
    }
  }

  String get otpCode => otpControllers.map((c) => c.text.trim()).join();

  void confirmOtp() {
    if (otpCode.length < 5) {
      _showError('Please enter the 5-digit verification code');
      return;
    }
    Get.toNamed(AppRoutes.resetPassword);
  }

  void confirmResetPassword() {
    final password = resetPasswordController.text;
    final confirm = resetConfirmPasswordController.text;
    if (password.length < 6) {
      _showError('Password must be at least 6 characters');
      return;
    }
    if (password != confirm) {
      _showError('Passwords do not match');
      return;
    }
    Get.offAllNamed(AppRoutes.signIn);
    _showSuccess('Password Updated', 'You can now sign in with your new password.');
  }

  void createAccount() {
    final name = fullNameController.text.trim();
    final email = signUpEmailController.text.trim();
    final password = signUpPasswordController.text;
    final confirm = signUpConfirmPasswordController.text;

    if (name.isEmpty) {
      _showError('Please enter your full name');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      _showError('Please enter a valid email address');
      return;
    }
    if (password.length < 6) {
      _showError('Password must be at least 6 characters');
      return;
    }
    if (password != confirm) {
      _showError('Passwords do not match');
      return;
    }
    Get.toNamed(AppRoutes.subscription);
  }

  void selectPlan(String planId) {
    selectedPlanId.value = planId;
  }

  void continueWithPlan() {
    Get.offAllNamed(AppRoutes.home);
  }

  void _showError(String message) {
    Get.snackbar(
      'Attention',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      backgroundColor: AppColors.error,
      colorText: Colors.white,
    );
  }

  void _showSuccess(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      backgroundColor: AppColors.textPrimary,
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    signInEmailController.dispose();
    signInPasswordController.dispose();
    fullNameController.dispose();
    signUpEmailController.dispose();
    signUpPasswordController.dispose();
    signUpConfirmPasswordController.dispose();
    forgotEmailController.dispose();
    for (final c in otpControllers) {
      c.dispose();
    }
    for (final f in otpFocusNodes) {
      f.dispose();
    }
    resetPasswordController.dispose();
    resetConfirmPasswordController.dispose();
    super.onClose();
  }
}
