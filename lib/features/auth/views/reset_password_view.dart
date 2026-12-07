import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_scaffold.dart';

/// Stateless Reset Password screen driven by [AuthController].
class ResetPasswordView extends GetView<AuthController> {
  const ResetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Reset Your Password',
      subtitle:
          'Create a new password to keep your personal memories,\nletters, and stories safe.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => AppTextField(
              label: 'Password',
              hintText: '********',
              controller: controller.resetPasswordController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: controller.obscureResetPassword.value,
              onToggleObscure: controller.toggleResetPasswordVisibility,
            ),
          ),
          SizedBox(height: context.h(18)),
          Obx(
            () => AppTextField(
              label: 'Re Type Password',
              hintText: '********',
              controller: controller.resetConfirmPasswordController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: controller.obscureResetConfirmPassword.value,
              onToggleObscure: controller.toggleResetConfirmPasswordVisibility,
            ),
          ),
          SizedBox(height: context.h(28)),
          AppPrimaryButton(
            label: 'CONFIRM',
            onPressed: controller.confirmResetPassword,
          ),
        ],
      ),
    );
  }
}
