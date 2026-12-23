import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_error.dart';
import '../widgets/auth_scaffold.dart';

/// Stateless 5-digit OTP verification screen driven by [AuthController].
class OtpView extends GetView<AuthController> {
  const OtpView({super.key});

  @override
  Widget build(BuildContext context) {
    final boxSize = context.w(54);
    final boxRadius = context.w(14);
    return AuthScaffold(
      title: AuthStrings.get('otp_title'),
      subtitle: controller.otpForSignUp.value
          ? AuthStrings.get('otp_subtitle_signup')
          : AuthStrings.get('otp_subtitle_reset'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (controller.otpEmail.isNotEmpty) ...[
            Text(
              controller.otpEmail,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: context.h(22)),
          ],
          Text(
            AuthStrings.get('otp_enter_code'),
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: context.h(14)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (index) {
              return Flexible(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.w(3)),
                  child: SizedBox(
                    width: boxSize,
                    height: boxSize,
                    child: TextField(
                      controller: controller.otpControllers[index],
                      focusNode: controller.otpFocusNodes[index],
                      autofocus: index == 0,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      // No length limit: a whole code can be pasted.
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (value) =>
                          controller.onOtpDigitChanged(index, value),
                      style: TextStyle(
                        fontSize: context.sp(21),
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: '-',
                        hintStyle: TextStyle(
                          fontSize: context.sp(21),
                          color: AppColors.textHint,
                        ),
                        filled: true,
                        fillColor: AppColors.paper,
                        contentPadding: EdgeInsets.zero,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(boxRadius),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(boxRadius),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const AuthError(AuthForm.otp),
          Obx(
            () => AppPrimaryButton(
              label: AuthStrings.get('otp_confirm'),
              isLoading: controller.isSubmitting.value,
              onPressed: controller.confirmOtp,
            ),
          ),
          SizedBox(height: context.h(8)),
          Center(
            child: Obx(
              () => TextButton(
                onPressed: controller.isSubmitting.value
                    ? null
                    : controller.resendOtp,
                child: Text(AuthStrings.get('otp_resend')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
