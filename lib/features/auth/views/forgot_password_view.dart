import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_error.dart';
import '../widgets/auth_scaffold.dart';

/// Stateless Forgot Password screen driven by [AuthController].
class ForgotPasswordView extends GetView<AuthController> {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: AuthStrings.get('forgot_title'),
      subtitle: AuthStrings.get('forgot_subtitle'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: AuthStrings.get('email_address'),
            hintText: AuthStrings.get('email_hint'),
            controller: controller.forgotEmailController,
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onSubmitted: controller.sendOtp,
          ),
          const AuthError(AuthForm.forgot),
          Obx(
            () => AppPrimaryButton(
              label: AuthStrings.get('forgot_send_otp'),
              isLoading: controller.isSubmitting.value,
              onPressed: controller.sendOtp,
            ),
          ),
        ],
      ),
    );
  }
}
