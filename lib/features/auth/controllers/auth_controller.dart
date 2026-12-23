import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/storage_service.dart';
import '../../../core/widgets/snakbar/custom_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../onboarding/models/onboarding_draft.dart';
import '../data/auth_api.dart';
import '../models/plan_model.dart';

/// The forms that can show an error above their button.
enum AuthForm { signIn, signUp, forgot, otp, reset }

/// Manages authentication, password recovery, and OTP.
class AuthController extends GetxController {
  AuthController({AuthApi? api})
    : _api = api ?? AuthApi(Get.find<ApiServices>());

  final AuthApi _api;

  // Sign In
  final TextEditingController signInEmailController = TextEditingController();
  final TextEditingController signInPasswordController =
      TextEditingController();
  final RxBool obscureSignInPassword = true.obs;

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

  /// A request is running: the buttons show it and ignore more taps.
  final RxBool isSubmitting = false.obs;

  /// What is wrong with each form, until the user types again.
  final RxMap<AuthForm, String> errors = <AuthForm, String>{}.obs;

  late final List<TextEditingController> _fields = [
    signInEmailController,
    signInPasswordController,
    fullNameController,
    signUpEmailController,
    signUpPasswordController,
    signUpConfirmPasswordController,
    forgotEmailController,
    ...otpControllers,
    resetPasswordController,
    resetConfirmPasswordController,
  ];

  @override
  void onInit() {
    super.onInit();
    for (final field in _fields) {
      field.addListener(_clearErrorsWhenTyping);
    }
  }

  String _typed = '';

  /// Moving the cursor also calls this; only new text clears the error.
  void _clearErrorsWhenTyping() {
    final typed = _fields.map((field) => field.text).join('\n');
    if (typed == _typed) return;
    _typed = typed;
    if (errors.isNotEmpty) errors.clear();
  }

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
      errors[AuthForm.signIn] = AuthStrings.get('err_invalid_email');
      return;
    }
    if (password.isEmpty) {
      errors[AuthForm.signIn] = AuthStrings.get('err_enter_password');
      return;
    }
    errors.clear();
    await _submit(() async {
      final session = await _api.login(email: email, password: password);
      await _startSession(session);
      signInPasswordController.clear();
      Get.offAllNamed(AppRoutes.home);
    });
  }

  void openForgotPassword() {
    errors.clear();
    Get.toNamed(AppRoutes.forgotPassword);
  }

  Future<void> sendOtp() async {
    final email = forgotEmailController.text.trim();
    if (!_isEmail(email)) {
      errors[AuthForm.forgot] = AuthStrings.get('err_invalid_email');
      return;
    }
    await _submit(() async {
      await _api.forgotPassword(email);
      _resetEmail = email;
      otpForSignUp.value = false;
      for (final c in otpControllers) {
        c.clear();
      }
      // The page itself says that a code was sent.
      Get.toNamed(AppRoutes.otp);
    });
  }

  /// One digit moves on to the next box; a pasted code fills all the boxes.
  void onOtpDigitChanged(int index, String value) {
    if (value.isEmpty) {
      if (index > 0) otpFocusNodes[index - 1].requestFocus();
      return;
    }
    final count = otpControllers.length;
    final whole = value.length >= count;
    // A whole code may be pasted into any box. Otherwise the last digit counts,
    // so typing over a digit replaces it.
    final digits = value.substring(value.length - (whole ? count : 1));
    var box = whole ? 0 : index;
    for (final digit in digits.split('')) {
      if (box >= count) break;
      otpControllers[box++].value = TextEditingValue(
        text: digit,
        selection: const TextSelection.collapsed(offset: 1),
      );
    }
    if (box < count) {
      otpFocusNodes[box].requestFocus();
    } else if (whole) {
      otpFocusNodes[index].unfocus();
    }
  }

  String get otpCode => otpControllers.map((c) => c.text.trim()).join();

  Future<void> confirmOtp() async {
    if (otpCode.length < 5) {
      errors[AuthForm.otp] = AuthStrings.get('err_enter_code');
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
    if (password.length < 8) {
      errors[AuthForm.reset] = AuthStrings.get('err_password_min');
      return;
    }
    if (password != confirm) {
      errors[AuthForm.reset] = AuthStrings.get('err_passwords_mismatch');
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
      CustomSnackBar.success(AuthStrings.get('password_updated_msg'));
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
      errors[AuthForm.signUp] = AuthStrings.get('err_enter_name');
      return;
    }
    if (!_isEmail(email)) {
      errors[AuthForm.signUp] = AuthStrings.get('err_invalid_email');
      return;
    }
    if (password.length < 8) {
      errors[AuthForm.signUp] = AuthStrings.get('err_password_min');
      return;
    }
    if (password != confirm) {
      errors[AuthForm.signUp] = AuthStrings.get('err_passwords_mismatch');
      return;
    }
    // Step 1: email a code to prove the address is theirs.
    await _submit(() async {
      await _api.sendSignUpCode(email);
      otpForSignUp.value = true;
      for (final c in otpControllers) {
        c.clear();
      }
      // The page itself says that a code was sent.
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
      if (PlanModel.paidPlansAvailable) {
        Get.offNamed(AppRoutes.subscription);
      } else {
        Get.offAllNamed(AppRoutes.home);
      }
    });
  }

  @override
  void onClose() {
    for (final field in _fields) {
      field.dispose();
    }
    for (final f in otpFocusNodes) {
      f.dispose();
    }
    super.onClose();
  }
}
