import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../controllers/more_controller.dart';
import '../widgets/more_subpage_scaffold.dart';
import '../../../core/constants/strings/more_strings.dart';
import '../../../core/constants/strings/common_strings.dart';

/// Stateless Profile Update screen driven by [MoreController].
class ProfileUpdateView extends GetView<MoreController> {
  const ProfileUpdateView({super.key});

  @override
  Widget build(BuildContext context) {
    final avatarSize = context.w(108);
    return MoreSubpageScaffold(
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
                child: CircleAvatar(
                  radius: avatarSize / 2,
                  backgroundColor: AppColors.iconSurface,
                  child: ClipOval(
                    child: Obx(
                      () => controller.isUploadingAvatar.value
                          ? const CircularProgressIndicator(
                              color: AppColors.primary,
                            )
                          : AppNetworkImage(
                              url: controller.avatarUrl.value,
                              fallbackIcon: Icons.person_rounded,
                              width: avatarSize,
                              height: avatarSize,
                            ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: context.h(24)),
              AppTextField(
                label: MoreStrings.get('profile_name_label'),
                hintText: MoreStrings.get('profile_name_hint'),
                controller: controller.profileNameController,
                prefixIcon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
              ),
              SizedBox(height: context.h(16)),
              AppTextField(
                label: MoreStrings.get('profile_address_label'),
                hintText: MoreStrings.get('profile_address_hint'),
                controller: controller.profileAddressController,
                prefixIcon: Icons.home_outlined,
              ),
              SizedBox(height: context.h(16)),
              Text(
                MoreStrings.get('profile_upload_image'),
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: context.sp(14),
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: context.h(8)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.w(10),
                  vertical: context.h(8),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(context.w(8)),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    OutlinedButton(
                      onPressed: controller.chooseProfileImage,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFFF3F1EE),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(context.w(6)),
                        ),
                      ),
                      child: Text(
                        MoreStrings.get('profile_choose_image'),
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: context.sp(13),
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    SizedBox(width: context.w(12)),
                    Expanded(
                      child: Obx(
                        () => Text(
                          controller.selectedImageName.value,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: context.sp(12.5),
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: context.h(28)),
              Obx(
                () => AppPrimaryButton(
                  label: controller.isSaving.value
                      ? MoreStrings.get('more_saving')
                      : CommonStrings.get('save').toUpperCase(),
                  onPressed: controller.saveProfile,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
