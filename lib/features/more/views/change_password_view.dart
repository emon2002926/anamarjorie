import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../controllers/more_controller.dart';
import '../widgets/more_subpage_scaffold.dart';

/// Stateless Change Password screen driven by [MoreController].
class ChangePasswordView extends GetView<MoreController> {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return MoreSubpageScaffold(
      title: 'Change Password',
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          context.pagePadding,
          context.h(16),
          context.pagePadding,
          context.h(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Obx(
              () => AppTextField(
                label: 'Old Password',
                hintText: '********',
                controller: controller.oldPasswordController,
                obscureText: controller.obscureOldPassword.value,
                onToggleObscure: () => controller.obscureOldPassword.value =
                    !controller.obscureOldPassword.value,
              ),
            ),
            SizedBox(height: context.h(16)),
            Obx(
              () => AppTextField(
                label: 'New Password',
                hintText: '********',
                controller: controller.newPasswordController,
                obscureText: controller.obscureNewPassword.value,
                onToggleObscure: () => controller.obscureNewPassword.value =
                    !controller.obscureNewPassword.value,
              ),
            ),
            SizedBox(height: context.h(16)),
            Obx(
              () => AppTextField(
                label: 'Re Type Password',
                hintText: '********',
                controller: controller.confirmPasswordController,
                obscureText: controller.obscureConfirmPassword.value,
                onToggleObscure: () => controller.obscureConfirmPassword.value =
                    !controller.obscureConfirmPassword.value,
              ),
            ),
            SizedBox(height: context.h(28)),
            AppPrimaryButton(
              label: 'SAVE',
              onPressed: controller.saveChangedPassword,
            ),
          ],
        ),
      ),
    );
  }
}
