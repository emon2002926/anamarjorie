import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../routes/app_routes.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../../onboarding/controllers/onboarding_controller.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_scaffold.dart';

/// Stateless Sign In screen driven by [AuthController].
class SignInView extends GetView<AuthController> {
  const SignInView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: AuthStrings.get('sign_in_title'),
      subtitle: AuthStrings.get('sign_in_subtitle'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: AuthStrings.get('email_address'),
            hintText: AuthStrings.get('email_hint'),
            controller: controller.signInEmailController,
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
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
              trailingLabelWidget: GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.forgotPassword),
                child: Text(
                  AuthStrings.get('sign_in_forgot_password'),
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: context.sp(12.5),
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
          Obx(() {
            final error = controller.signInError.value;
            if (error.isEmpty) return SizedBox(height: context.h(24));
            return Padding(
              padding: EdgeInsets.only(
                top: context.h(10),
                bottom: context.h(18),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    size: context.sp(16),
                    color: AppColors.error,
                  ),
                  SizedBox(width: context.w(6)),
                  Expanded(
                    child: Text(
                      error,
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(12.5),
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          AppPrimaryButton(
            label: AuthStrings.get('sign_in_login'),
            onPressed: controller.signIn,
          ),
          SizedBox(height: context.h(20)),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              Text(
                AuthStrings.get('sign_in_no_account'),
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: context.sp(13.5),
                  color: AppColors.textSecondary,
                ),
              ),
              GestureDetector(
                onTap: OnboardingController.startSignUp,
                child: Text(
                  AuthStrings.get('sign_in_sign_up'),
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: context.sp(13.5),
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
