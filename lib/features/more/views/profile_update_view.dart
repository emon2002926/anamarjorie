import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/user_avatar.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/dialogs/discard_guard.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../controllers/more_controller.dart';
import '../widgets/more_subpage_scaffold.dart';
import '../../../core/constants/strings/more_strings.dart';
import '../../../core/constants/strings/common_strings.dart';

class ProfileUpdateView extends GetView<MoreController> {
  const ProfileUpdateView({super.key});

  @override
  Widget build(BuildContext context) {
    final avatarSize = context.w(108);
    final page = MoreSubpageScaffold(
      title: MoreStrings.get('profile_title'),
      body: PullToRefresh(
        onRefresh: controller.loadProfile,
        child: SingleChildScrollView(
          physics: PullToRefresh.physics,
          padding: EdgeInsets.fromLTRB(
            context.pagePadding,
            context.h(12),
            context.pagePadding,
            context.h(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Obx(
                  () => controller.isUploadingAvatar.value
                      ? CircleAvatar(
                          radius: avatarSize / 2,
                          backgroundColor: AppColors.warmTintStrong,
                          child: const CircularProgressIndicator(
                            color: AppColors.warm,
                          ),
                        )
                      : UserAvatar(size: avatarSize),
                ),
              ),
              SizedBox(height: context.h(6)),
              Center(
                child: TextButton.icon(
                  onPressed: controller.chooseProfileImage,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(MoreStrings.get('profile_choose_image')),
                ),
              ),
              SizedBox(height: context.h(14)),
              AppTextField(
                fillColor: AppColors.warmPaper,
                label: MoreStrings.get('profile_name_label'),
                hintText: MoreStrings.get('profile_name_hint'),
                controller: controller.profileNameController,
                prefixIcon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: context.h(16)),
              AppTextField(
                fillColor: AppColors.warmPaper,
                label: MoreStrings.get('profile_address_label'),
                hintText: MoreStrings.get('profile_address_hint'),
                controller: controller.profileAddressController,
                prefixIcon: Icons.home_outlined,
              ),
              SizedBox(height: context.h(28)),
              Obx(
                () => AppPrimaryButton(
                  label: CommonStrings.get('save'),
                  isLoading: controller.isSaving.value,
                  onPressed: controller.saveProfile,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return DiscardGuard(
      watch: [
        controller.profileNameController,
        controller.profileAddressController,
      ],
      isDirty: () => controller.profileEdited,
      child: page,
    );
  }
}
