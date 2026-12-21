import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_scaffold.dart';

/// Stateless Forget Password screen driven by [AuthController].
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
          ),
          SizedBox(height: context.h(26)),
          AppPrimaryButton(
            label: AuthStrings.get('forgot_send_otp'),
            onPressed: controller.sendOtp,
          ),
        ],
      ),
    );
  }
}
