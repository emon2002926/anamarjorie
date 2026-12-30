import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../../../routes/app_routes.dart';
import '../../onboarding/widgets/step_header.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_error.dart';
import '../widgets/auth_link.dart';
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
      child: AutofillGroup(
        onDisposeAction: AutofillContextAction.cancel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: AuthStrings.get('sign_up_full_name'),
              hintText: AuthStrings.get('sign_up_name_hint'),
              controller: controller.fullNameController,
              prefixIcon: Icons.person_outline_rounded,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: context.h(16)),
            AppTextField(
              label: AuthStrings.get('email_address'),
              hintText: AuthStrings.get('email_hint'),
              controller: controller.signUpEmailController,
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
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
                autofillHints: const [AutofillHints.newPassword],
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
                onToggleObscure:
                    controller.toggleSignUpConfirmPasswordVisibility,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: controller.createAccount,
              ),
            ),
            SizedBox(height: context.h(14)),
            const _Terms(),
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
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  AuthStrings.get('sign_up_have_account'),
                  style: TextStyle(
                    fontSize: context.sp(15.5),
                    color: AppColors.textSecondary,
                  ),
                ),
                AuthLink(
                  label: AuthStrings.get('sign_up_sign_in'),
                  fontSize: context.sp(15.5),
                  onTap: controller.backToSignIn,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The sentence about the Terms and the Privacy Policy, with each name as the
/// link to its page.
class _Terms extends StatefulWidget {
  const _Terms();

  @override
  State<_Terms> createState() => _TermsState();
}

class _TermsState extends State<_Terms> {
  final _termsTap = TapGestureRecognizer()
    ..onTap = () => Get.toNamed(AppRoutes.termsConditions);
  final _policyTap = TapGestureRecognizer()
    ..onTap = () => Get.toNamed(AppRoutes.privacyPolicy);

  @override
  void dispose() {
    _termsTap.dispose();
    _policyTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: context.sp(14),
      color: AppColors.textSecondary,
      height: 1.4,
    );
    final text = AuthStrings.get('sign_up_terms');
    // In the order the sentence names them.
    final links = [
      (AuthStrings.get('sign_up_terms_name'), _termsTap),
      (AuthStrings.get('sign_up_policy_name'), _policyTap),
    ];
    final spans = <TextSpan>[];
    var from = 0;
    for (final (name, tap) in links) {
      final at = text.indexOf(name, from);
      if (at < 0) continue;
      spans.add(TextSpan(text: text.substring(from, at)));
      spans.add(
        TextSpan(
          text: name,
          recognizer: tap,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
            decorationColor: AppColors.primary,
          ),
        ),
      );
      from = at + name.length;
    }
    spans.add(TextSpan(text: text.substring(from)));
    return Text.rich(TextSpan(children: spans), style: style);
  }
}
