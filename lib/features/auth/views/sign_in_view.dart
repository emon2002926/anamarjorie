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
import '../widgets/auth_link.dart';
import '../widgets/auth_scaffold.dart';

class SignInView extends GetView<AuthController> {
  const SignInView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: AuthStrings.get('sign_in_title'),
      subtitle: AuthStrings.get('sign_in_subtitle'),
      showLanguageButton: true,
      child: AutofillGroup(
        // Leaving without signing in must not offer to save what was typed.
        onDisposeAction: AutofillContextAction.cancel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: AuthStrings.get('email_address'),
              hintText: AuthStrings.get('email_hint'),
              controller: controller.signInEmailController,
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
            ),
            // The link beside "Password" brings its own room above the words.
            Obx(
              () => AppTextField(
                label: AuthStrings.get('password'),
                hintText: '********',
                controller: controller.signInPasswordController,
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: controller.obscureSignInPassword.value,
                onToggleObscure: controller.toggleSignInPasswordVisibility,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: controller.signIn,
                trailingLabelWidget: AuthLink(
                  label: AuthStrings.get('sign_in_forgot_password'),
                  fontSize: context.sp(14.5),
                  alignment: Alignment.bottomCenter,
                  onTap: controller.openForgotPassword,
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
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  AuthStrings.get('sign_in_no_account'),
                  style: TextStyle(
                    fontSize: context.sp(15.5),
                    color: AppColors.textSecondary,
                  ),
                ),
                AuthLink(
                  label: AuthStrings.get('sign_in_sign_up'),
                  fontSize: context.sp(15.5),
                  onTap: OnboardingController.startSignUp,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
