import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_scaffold.dart';

/// Stateless Sign Up ("Create Your Legacy") screen driven by [AuthController].
class SignUpView extends GetView<AuthController> {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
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
          ),
          SizedBox(height: context.h(16)),
          AppTextField(
            label: AuthStrings.get('email_address'),
            hintText: AuthStrings.get('email_hint'),
            controller: controller.signUpEmailController,
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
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
            ),
          ),
          SizedBox(height: context.h(14)),
          Text(
            AuthStrings.get('sign_up_terms'),
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: context.sp(12),
              fontStyle: FontStyle.italic,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          SizedBox(height: context.h(16)),
          AppPrimaryButton(
            label: AuthStrings.get('sign_up_create_account'),
            onPressed: controller.createAccount,
          ),
          SizedBox(height: context.h(18)),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              Text(
                AuthStrings.get('sign_up_have_account'),
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: context.sp(13.5),
                  color: AppColors.textSecondary,
                ),
              ),
              GestureDetector(
                onTap: controller.backToSignIn,
                child: Text(
                  AuthStrings.get('sign_up_sign_in'),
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
