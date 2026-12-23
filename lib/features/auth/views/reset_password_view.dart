import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_error.dart';
import '../widgets/auth_scaffold.dart';

/// Stateless Reset Password screen driven by [AuthController].
class ResetPasswordView extends GetView<AuthController> {
  const ResetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: AuthStrings.get('reset_title'),
      subtitle: AuthStrings.get('reset_subtitle'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => AppTextField(
              label: AuthStrings.get('password'),
              hintText: '********',
              controller: controller.resetPasswordController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: controller.obscureResetPassword.value,
              onToggleObscure: controller.toggleResetPasswordVisibility,
              textInputAction: TextInputAction.next,
            ),
          ),
          SizedBox(height: context.h(18)),
          Obx(
            () => AppTextField(
              label: AuthStrings.get('reset_retype_password'),
              hintText: '********',
              controller: controller.resetConfirmPasswordController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: controller.obscureResetConfirmPassword.value,
              onToggleObscure: controller.toggleResetConfirmPasswordVisibility,
              textInputAction: TextInputAction.done,
              onSubmitted: controller.confirmResetPassword,
            ),
          ),
          const AuthError(AuthForm.reset),
          Obx(
            () => AppPrimaryButton(
              label: AuthStrings.get('reset_confirm'),
              isLoading: controller.isSubmitting.value,
              onPressed: controller.confirmResetPassword,
            ),
          ),
        ],
      ),
    );
  }
}
