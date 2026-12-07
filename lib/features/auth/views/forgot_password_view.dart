import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
      title: 'Forget Password',
      subtitle:
          "Forgot your password? Don't worry. We'll help you get back\nto your precious memories.",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Email Address',
            hintText: 'Rhebhek@gmail.com',
            controller: controller.forgotEmailController,
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          SizedBox(height: context.h(26)),
          AppPrimaryButton(
            label: 'SEND OTP',
            onPressed: controller.sendOtp,
          ),
        ],
      ),
    );
  }
}
