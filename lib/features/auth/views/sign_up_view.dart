import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../../onboarding/widgets/step_header.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_error.dart';
import '../widgets/auth_scaffold.dart';

/// Last sign-up step: the account itself, driven by [AuthController].
class SignUpView extends GetView<AuthController> {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      step: StepHeader.total,
      title: AuthStrings.get('sign_up_title'),
      subtitle: AuthStrings.get('sign_up_subtitle'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: AuthStrings.get('sign_up_full_name'),
            hintText: AuthStrings.get('sign_up_name_hint'),
            controller: controller.fullNameController,
            prefixIcon: Icons.person_outline_rounded,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
          ),
          SizedBox(height: context.h(16)),
          AppTextField(
            label: AuthStrings.get('email_address'),
            hintText: AuthStrings.get('email_hint'),
            controller: controller.signUpEmailController,
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          SizedBox(height: context.h(16)),
          Obx(
            () => AppTextField(
              label: AuthStrings.get('password'),
              hintText: '********',
              controller: controller.signUpPasswordController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: controller.obscureSignUpPassword.value,
              onToggleObscure: controller.toggleSignUpPasswordVisibility,
              textInputAction: TextInputAction.next,
            ),
          ),
          SizedBox(height: context.h(16)),
          Obx(
            () => AppTextField(
              label: AuthStrings.get('sign_up_confirm_password'),
              hintText: '********',
              controller: controller.signUpConfirmPasswordController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: controller.obscureSignUpConfirmPassword.value,
              onToggleObscure: controller.toggleSignUpConfirmPasswordVisibility,
              textInputAction: TextInputAction.done,
              onSubmitted: controller.createAccount,
            ),
          ),
          SizedBox(height: context.h(14)),
          Text(
            AuthStrings.get('sign_up_terms'),
            style: TextStyle(
              fontSize: context.sp(14),
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const AuthError(AuthForm.signUp),
          Obx(
            () => AppPrimaryButton(
              label: AuthStrings.get('sign_up_create_account'),
              isLoading: controller.isSubmitting.value,
              onPressed: controller.createAccount,
            ),
          ),
          SizedBox(height: context.h(18)),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              Text(
                AuthStrings.get('sign_up_have_account'),
                style: TextStyle(
                  fontSize: context.sp(15.5),
                  color: AppColors.textSecondary,
                ),
              ),
              GestureDetector(
                onTap: controller.backToSignIn,
                child: Text(
                  AuthStrings.get('sign_up_sign_in'),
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
