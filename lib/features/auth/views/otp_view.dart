import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_scaffold.dart';

/// Stateless 5-digit OTP verification screen driven by [AuthController].
class OtpView extends GetView<AuthController> {
  const OtpView({super.key});

  @override
  Widget build(BuildContext context) {
    final boxSize = context.w(54);
    final boxRadius = context.w(8);
    return AuthScaffold(
      title: AuthStrings.get('otp_title'),
      subtitle: controller.otpForSignUp.value
          ? AuthStrings.get('otp_subtitle_signup')
          : AuthStrings.get('otp_subtitle_reset'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AuthStrings.get('otp_enter_code'),
            style: TextStyle(
              fontFamily: 'Georgia',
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
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(1),
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      onChanged: (value) =>
                          controller.onOtpDigitChanged(index, value),
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(18),
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: '-',
                        hintStyle: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: context.sp(18),
                          color: AppColors.textHint,
                        ),
                        filled: true,
                        fillColor: Colors.white,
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
          SizedBox(height: context.h(28)),
          AppPrimaryButton(
            label: AuthStrings.get('otp_confirm'),
            onPressed: controller.confirmOtp,
          ),
          SizedBox(height: context.h(18)),
          Center(
            child: GestureDetector(
              onTap: controller.resendOtp,
              child: Text(
                AuthStrings.get('otp_resend'),
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
