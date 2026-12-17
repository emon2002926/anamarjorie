import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/storage_service.dart';
import '../../../core/widgets/snakbar/custom_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../onboarding/models/onboarding_draft.dart';
import '../data/auth_api.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../models/plan_model.dart';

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

  bool get isFree => id == PlanModel.free.id;

  factory SubscriptionPlan.fromPlan(PlanModel plan) {
    final (icon, color) = switch (plan.id) {
      'Monthly' => (Icons.emoji_events_rounded, const Color(0xFFE0A822)),
      'Yearly' => (Icons.workspace_premium_rounded, const Color(0xFFE5B82E)),
      _ => (Icons.star_rounded, const Color(0xFFE0B422)),
    };
    return SubscriptionPlan(
      id: plan.id,
      title: plan.name,
      price: plan.priceWithInterval,
      features: plan.features,
      icon: icon,
      iconColor: color,
      badgeText: plan.id == 'Yearly' ? 'Best value' : null,
    );
  }
}

/// Manages authentication, password recovery, OTP, and plan selection state.
class AuthController extends GetxController {
  AuthController({AuthApi? api})
    : _api = api ?? AuthApi(Get.find<ApiServices>());

  final AuthApi _api;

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

  // Subscription (filled from GET /plans)
  final RxList<SubscriptionPlan> plans = <SubscriptionPlan>[].obs;
  final RxString selectedPlanId = 'Free'.obs;
  final RxBool isSubmitting = false.obs;

  // Kept between the forgot-password, OTP and reset screens.
  String _resetEmail = '';
  String _resetToken = '';

  /// True while the OTP screen is verifying a new sign-up (not a password reset).
  final RxBool otpForSignUp = false.obs;

  /// Email the current OTP screen sent its code to.
  String get otpEmail =>
      otpForSignUp.value ? signUpEmailController.text.trim() : _resetEmail;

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

  @override
  void onInit() {
    super.onInit();
    loadPlans();
  }

  Future<void> loadPlans() async {
    try {
      final result = await _api.fetchPlans();
      plans.assignAll(result.map(SubscriptionPlan.fromPlan));
    } catch (_) {
      plans.assignAll([SubscriptionPlan.fromPlan(PlanModel.free)]);
    }
  }

  /// Runs [action] once at a time; API errors are already shown by ApiServices.
  Future<void> _submit(Future<void> Function() action) async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    try {
      await action();
    } catch (_) {
      // ApiServices has shown the server's message.
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> _startSession(AuthSession session) async {
    await StorageService.saveToken(session.access);
    await StorageService.saveRefreshToken(session.refresh);
  }

  bool _isEmail(String value) => GetUtils.isEmail(value);

  Future<void> signIn() async {
    final email = signInEmailController.text.trim();
    final password = signInPasswordController.text;
    if (!_isEmail(email)) {
      signInError.value = 'Please enter a valid email address';
      return;
    }
    if (password.isEmpty) {
      signInError.value = 'Please enter your password';
      return;
    }
    signInError.value = '';
    await _submit(() async {
      final session = await _api.login(email: email, password: password);
      await _startSession(session);
      signInPasswordController.clear();
      Get.offAllNamed(AppRoutes.home);
    });
  }

  Future<void> sendOtp() async {
    final email = forgotEmailController.text.trim();
    if (!_isEmail(email)) {
      _showError('Please enter a valid email address');
      return;
    }
    await _submit(() async {
      final message = await _api.forgotPassword(email);
      _resetEmail = email;
      otpForSignUp.value = false;
      for (final c in otpControllers) {
        c.clear();
      }
      if (message != null) CustomSnackBar.info(message);
      Get.toNamed(AppRoutes.otp);
    });
  }

  void onOtpDigitChanged(int index, String value) {
    if (value.isNotEmpty && index < otpFocusNodes.length - 1) {
      otpFocusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      otpFocusNodes[index - 1].requestFocus();
    }
  }

  String get otpCode => otpControllers.map((c) => c.text.trim()).join();

  Future<void> confirmOtp() async {
    if (otpCode.length < 5) {
      _showError('Please enter the 5-digit verification code');
      return;
    }
    if (otpForSignUp.value) {
      await _registerWithCode();
      return;
    }
    await _submit(() async {
      _resetToken = await _api.verifyOtp(email: _resetEmail, code: otpCode);
      Get.toNamed(AppRoutes.resetPassword);
    });
  }

  /// Sends a fresh code to the email on the OTP screen.
  Future<void> resendOtp() async {
    await _submit(() async {
      final message = otpForSignUp.value
          ? await _api.sendSignUpCode(otpEmail)
          : await _api.forgotPassword(otpEmail);
      for (final c in otpControllers) {
        c.clear();
      }
      if (message != null) CustomSnackBar.info(message);
    });
  }

  Future<void> confirmResetPassword() async {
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
    await _submit(() async {
      await _api.resetPassword(
        email: _resetEmail,
        resetToken: _resetToken,
        password: password,
      );
      resetPasswordController.clear();
      resetConfirmPasswordController.clear();
      _resetToken = '';
      backToSignIn();
      _showSuccess(
        'Password Updated',
        'You can now sign in with your new password.',
      );
    });
  }

  /// Pops back to the Sign In screen already on the stack. (offAllNamed
  /// would remove the route that owns this controller, and GetX would then
  /// dispose the text fields the new Sign In screen is using.)
  void backToSignIn() {
    Get.until(
      (route) => route.settings.name == AppRoutes.signIn || route.isFirst,
    );
    if (Get.currentRoute != AppRoutes.signIn) Get.offAllNamed(AppRoutes.signIn);
  }

  Future<void> createAccount() async {
    final name = fullNameController.text.trim();
    final email = signUpEmailController.text.trim();
    final password = signUpPasswordController.text;
    final confirm = signUpConfirmPasswordController.text;

    if (name.isEmpty) {
      _showError('Please enter your full name');
      return;
    }
    if (!_isEmail(email)) {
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
    // Step 1: email a code to prove the address is theirs.
    await _submit(() async {
      final message = await _api.sendSignUpCode(email);
      otpForSignUp.value = true;
      for (final c in otpControllers) {
        c.clear();
      }
      if (message != null) CustomSnackBar.info(message);
      Get.toNamed(AppRoutes.otp);
    });
  }

  /// Step 2: create the account with the code from the email.
  Future<void> _registerWithCode() async {
    await _submit(() async {
      final session = await _api.register(
        fullName: fullNameController.text.trim(),
        email: signUpEmailController.text.trim(),
        password: signUpPasswordController.text,
        code: otpCode,
        regionId: OnboardingDraft.regionId,
        children: OnboardingDraft.childNames,
      );
      await _startSession(session);
      OnboardingDraft.clear();
      signUpPasswordController.clear();
      signUpConfirmPasswordController.clear();
      otpForSignUp.value = false;
      Get.offNamed(AppRoutes.subscription);
    });
  }

  void selectPlan(String planId) {
    selectedPlanId.value = planId;
  }

  Future<void> continueWithPlan() async {
    final plan = plans.firstWhereOrNull((p) => p.id == selectedPlanId.value);
    if (plan != null && !plan.isFree) {
      // The purchase result is verified by the backend in the background; the
      // user lands on Home either way and the plan updates when it is confirmed.
      final started = await Get.find<SubscriptionController>().buy(plan.id);
      if (!started) return;
    }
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
