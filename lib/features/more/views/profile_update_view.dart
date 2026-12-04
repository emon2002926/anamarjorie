import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/screen_size.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_primary_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/more_controller.dart';
import '../widgets/more_subpage_scaffold.dart';

/// Stateless Profile Update screen driven by [MoreController].
class ProfileUpdateView extends GetView<MoreController> {
  const ProfileUpdateView({super.key});

  @override
  Widget build(BuildContext context) {
    final avatarSize = context.w(108);
    return MoreSubpageScaffold(
      title: 'Profile Update',
      body: SingleChildScrollView(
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
                  child: Image.asset(
                    'assets/avatar.png',
                    width: avatarSize,
                    height: avatarSize,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.person_rounded,
                      size: context.sp(52),
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: context.h(24)),
            AppTextField(
              label: 'Name',
              hintText: 'Full Name',
              controller: controller.profileNameController,
              prefixIcon: Icons.person_outline_rounded,
              textCapitalization: TextCapitalization.words,
            ),
            SizedBox(height: context.h(16)),
            AppTextField(
              label: 'Address',
              hintText: 'Type here.....',
              controller: controller.profileAddressController,
              prefixIcon: Icons.home_outlined,
            ),
            SizedBox(height: context.h(16)),
            Text(
              'Upload Image',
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
                      'Choose your image',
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
            AppPrimaryButton(
              label: 'SAVE',
              onPressed: controller.saveProfile,
            ),
          ],
        ),
      ),
    );
  }
}
