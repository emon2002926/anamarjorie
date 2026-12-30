import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../controllers/more_controller.dart';
import '../widgets/more_subpage_scaffold.dart';
import '../../../core/constants/strings/more_strings.dart';
import '../../../core/constants/strings/common_strings.dart';

class ChangePasswordView extends GetView<MoreController> {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return MoreSubpageScaffold(
      title: MoreStrings.get('password_title'),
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
                fillColor: AppColors.warmPaper,
                label: MoreStrings.get('password_old'),
                hintText: '********',
                controller: controller.oldPasswordController,
                obscureText: controller.obscureOldPassword.value,
                onToggleObscure: () => controller.obscureOldPassword.value =
                    !controller.obscureOldPassword.value,
                textInputAction: TextInputAction.next,
              ),
            ),
            SizedBox(height: context.h(16)),
            Obx(
              () => AppTextField(
                fillColor: AppColors.warmPaper,
                label: MoreStrings.get('password_new'),
                hintText: '********',
                controller: controller.newPasswordController,
                obscureText: controller.obscureNewPassword.value,
                onToggleObscure: () => controller.obscureNewPassword.value =
                    !controller.obscureNewPassword.value,
                textInputAction: TextInputAction.next,
              ),
            ),
            SizedBox(height: context.h(16)),
            Obx(
              () => AppTextField(
                fillColor: AppColors.warmPaper,
                label: MoreStrings.get('password_retype'),
                hintText: '********',
                controller: controller.confirmPasswordController,
                obscureText: controller.obscureConfirmPassword.value,
                onToggleObscure: () => controller.obscureConfirmPassword.value =
                    !controller.obscureConfirmPassword.value,
                textInputAction: TextInputAction.done,
                onSubmitted: controller.saveChangedPassword,
              ),
            ),
            SizedBox(height: context.h(28)),
            Obx(
              () => AppPrimaryButton(
                label: CommonStrings.get('save'),
                isLoading: controller.isSaving.value,
                onPressed: controller.saveChangedPassword,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
