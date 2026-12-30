import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/language_controller.dart';
import '../../../core/constants/strings/common_strings.dart';
import '../../../core/constants/strings/more_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../core/widgets/image/user_avatar.dart';
import '../../../core/widgets/language_selector.dart';
import '../../../routes/app_routes.dart';
import '../controllers/more_controller.dart';
import '../widgets/settings_group.dart';
import '../widgets/storage_card.dart';
import '../widgets/warm_panel.dart';

/// Profile tab: the user, then every setting with its current value.
class MoreView extends GetView<MoreController> {
  const MoreView({super.key});

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: context.h(22));
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.maxContentWidth),
          child: PullToRefresh(
            onRefresh: controller.loadProfile,
            child: SingleChildScrollView(
              physics: PullToRefresh.physics,
              padding: EdgeInsets.fromLTRB(
                context.pagePadding,
                context.h(12),
                context.pagePadding,
                context.h(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    MoreStrings.get('more_title'),
                    style: TextStyle(
                      fontFamily: AppFonts.title,
                      fontSize: context.sp(28),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: context.h(12)),
                  Obx(
                    () => controller.profileLoadFailed.value
                        ? Padding(
                            padding: EdgeInsets.only(bottom: context.h(12)),
                            child: RefreshError(
                              onRetry: controller.loadProfile,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const _ProfileCard(),
                  const StorageCard(),
                  gap,
                  Obx(
                    () => SettingsGroup(
                      title: MoreStrings.get('more_section_diary'),
                      rows: [
                        SettingsRow(
                          icon: Icons.child_care_rounded,
                          title: MoreStrings.get('more_children'),
                          value: controller.childNames.isEmpty
                              ? MoreStrings.get('more_children_add')
                              : controller.childNames,
                          onTap: () => Get.toNamed(AppRoutes.yourChildren),
                        ),
                        SettingsRow(
                          icon: Icons.public_rounded,
                          title: MoreStrings.get('more_region'),
                          value: controller.user.value?.regionLabel ?? '',
                          onTap: () {
                            controller.loadRegions();
                            Get.toNamed(AppRoutes.selectContinental);
                          },
                        ),
                        SettingsRow(
                          icon: Icons.translate_rounded,
                          title: CommonStrings.get('language'),
                          value: CommonStrings.get(
                            Get.find<LanguageController>().code.value == 'es'
                                ? 'spanish'
                                : 'english',
                          ),
                          onTap: showLanguageSelector,
                        ),
                      ],
                    ),
                  ),
                  gap,
                  Obx(
                    () => SettingsGroup(
                      title: MoreStrings.get('more_section_account'),
                      rows: [
                        SettingsRow(
                          icon: Icons.workspace_premium_outlined,
                          title: MoreStrings.get('sub_title'),
                          value: controller.currentPlan.localizedName,
                          onTap: controller.openSubscription,
                        ),
                        SettingsRow(
                          icon: Icons.lock_outline_rounded,
                          title: MoreStrings.get('more_change_password'),
                          onTap: () {
                            controller.preparePasswordForm();
                            Get.toNamed(AppRoutes.changePassword);
                          },
                        ),
                      ],
                    ),
                  ),
                  gap,
                  SettingsGroup(
                    title: MoreStrings.get('more_section_help'),
                    rows: [
                      SettingsRow(
                        icon: Icons.help_outline_rounded,
                        title: MoreStrings.get('more_faqs'),
                        onTap: () {
                          controller.loadFaqs();
                          Get.toNamed(AppRoutes.faqs);
                        },
                      ),
                      SettingsRow(
                        icon: Icons.info_outline_rounded,
                        title: MoreStrings.get('more_about_us'),
                        onTap: () => Get.toNamed(AppRoutes.aboutUs),
                      ),
                      SettingsRow(
                        icon: Icons.description_outlined,
                        title: MoreStrings.get('more_terms'),
                        onTap: () => Get.toNamed(AppRoutes.termsConditions),
                      ),
                      SettingsRow(
                        icon: Icons.shield_outlined,
                        title: MoreStrings.get('more_privacy'),
                        onTap: () => Get.toNamed(AppRoutes.privacyPolicy),
                      ),
                    ],
                  ),
                  gap,
                  SettingsGroup(
                    rows: [
                      SettingsRow(
                        icon: Icons.logout_rounded,
                        title: MoreStrings.get('more_log_out'),
                        onTap: controller.logOut,
                      ),
                    ],
                  ),
                  SizedBox(height: context.h(8)),
                  Center(
                    child: TextButton(
                      onPressed: controller.confirmDeleteAccount,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                      child: Text(MoreStrings.get('more_delete_account')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Photo, name, email and plan; opens the page to change them.
class _ProfileCard extends GetView<MoreController> {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return WarmPanel(
      onTap: () {
        controller.prepareProfileForm();
        Get.toNamed(AppRoutes.profileUpdate);
      },
      child: Padding(
        padding: EdgeInsets.all(context.w(16)),
        child: Obx(
          () => Row(
            children: [
              UserAvatar(size: context.w(68)),
              SizedBox(width: context.w(14)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.userName.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppFonts.title,
                        fontSize: context.sp(21),
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      controller.userEmail.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(14.5),
                        color: AppColors.warmMuted,
                      ),
                    ),
                    SizedBox(height: context.h(6)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.w(10),
                        vertical: context.h(3),
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warmTintStrong,
                        borderRadius: BorderRadius.circular(context.w(20)),
                      ),
                      child: Text(
                        controller.planLabel,
                        style: TextStyle(
                          fontSize: context.sp(13),
                          fontWeight: FontWeight.w700,
                          color: AppColors.warm,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.w(10)),
              CircleAvatar(
                radius: context.w(18),
                backgroundColor: AppColors.warm,
                child: Icon(
                  Icons.edit_outlined,
                  size: context.sp(18),
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
