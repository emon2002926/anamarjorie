import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../../onboarding/controllers/onboarding_controller.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_error.dart';
import '../widgets/auth_scaffold.dart';

/// Stateless Sign In screen driven by [AuthController].
class SignInView extends GetView<AuthController> {
  const SignInView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: AuthStrings.get('sign_in_title'),
      subtitle: AuthStrings.get('sign_in_subtitle'),
      showLanguageButton: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: AuthStrings.get('email_address'),
            hintText: AuthStrings.get('email_hint'),
            controller: controller.signInEmailController,
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          SizedBox(height: context.h(18)),
          Obx(
            () => AppTextField(
              label: AuthStrings.get('password'),
              hintText: '********',
              controller: controller.signInPasswordController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: controller.obscureSignInPassword.value,
              onToggleObscure: controller.toggleSignInPasswordVisibility,
              textInputAction: TextInputAction.done,
              onSubmitted: controller.signIn,
              trailingLabelWidget: GestureDetector(
                onTap: controller.openForgotPassword,
                child: Text(
                  AuthStrings.get('sign_in_forgot_password'),
                  style: TextStyle(
                    fontSize: context.sp(14.5),
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
          const AuthError(AuthForm.signIn),
          Obx(
            () => AppPrimaryButton(
              label: AuthStrings.get('sign_in_login'),
              isLoading: controller.isSubmitting.value,
              onPressed: controller.signIn,
            ),
          ),
          SizedBox(height: context.h(20)),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              Text(
                AuthStrings.get('sign_in_no_account'),
                style: TextStyle(
                  fontSize: context.sp(15.5),
                  color: AppColors.textSecondary,
                ),
              ),
              GestureDetector(
                onTap: OnboardingController.startSignUp,
                child: Text(
                  AuthStrings.get('sign_in_sign_up'),
                  style: TextStyle(
                    fontSize: context.sp(15.5),
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
