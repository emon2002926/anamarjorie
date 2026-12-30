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

class OtpView extends GetView<AuthController> {
  const OtpView({super.key});

  @override
  Widget build(BuildContext context) {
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
          _CodeField(controller: controller),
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
                onPressed:
                    controller.isSubmitting.value ||
                        controller.isResending.value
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

/// Five boxes drawn over one hidden text field, so that fast typing, Backspace,
/// pasting and the phone's own code suggestion all work as in any field.
class _CodeField extends StatelessWidget {
  const _CodeField({required this.controller});

  final AuthController controller;

  @override
  Widget build(BuildContext context) {
    final size = context.w(54);
    return Stack(
      children: [
        ListenableBuilder(
          listenable: Listenable.merge([
            controller.otpController,
            controller.otpFocusNode,
          ]),
          builder: (context, _) {
            final code = controller.otpController.text;
            // The box the next digit goes into.
            final next = code.length < AuthController.otpLength
                ? code.length
                : AuthController.otpLength - 1;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(AuthController.otpLength, (index) {
                final isNext =
                    controller.otpFocusNode.hasFocus && index == next;
                return Flexible(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.w(3)),
                    child: Container(
                      width: size,
                      height: size,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.paper,
                        borderRadius: BorderRadius.circular(context.w(14)),
                        border: Border.all(
                          color: isNext ? AppColors.primary : AppColors.border,
                          width: isNext ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        index < code.length ? code[index] : '-',
                        style: TextStyle(
                          fontSize: context.sp(21),
                          fontWeight: FontWeight.w600,
                          color: index < code.length
                              ? AppColors.textPrimary
                              : AppColors.textHint,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
        Positioned.fill(
          child: TextField(
            controller: controller.otpController,
            focusNode: controller.otpFocusNode,
            autofocus: true,
            autofillHints: const [AutofillHints.oneTimeCode],
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(AuthController.otpLength),
            ],
            onChanged: controller.onOtpChanged,
            // Only the boxes are seen. A long press still offers to paste.
            showCursor: false,
            expands: true,
            maxLines: null,
            style: const TextStyle(color: Colors.transparent, height: 1),
            decoration: const InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              counterText: '',
            ),
          ),
        ),
      ],
    );
  }
}
