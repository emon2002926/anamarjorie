import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/util/screen_size.dart';
import '../controllers/auth_controller.dart';

/// What is wrong with a form, right above its button. Goes away as soon as
/// the user types.
class AuthError extends GetView<AuthController> {
  const AuthError(this.form, {super.key});

  final AuthForm form;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final error = controller.errors[form];
      if (error == null) return SizedBox(height: context.h(24));
      return Padding(
        padding: EdgeInsets.only(top: context.h(12), bottom: context.h(16)),
        child: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: context.sp(18),
              color: AppColors.error,
            ),
            SizedBox(width: context.w(8)),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: TextStyle(
                    fontSize: context.sp(14.5),
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
