import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../routes/app_routes.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../controllers/more_controller.dart';
import 'legal_info_view.dart';
import '../../../core/constants/strings/more_strings.dart';
import '../../../core/constants/strings/common_strings.dart';
import '../../../core/constants/language_controller.dart';
import '../../../core/widgets/language_selector.dart';

/// Stateless More tab view with Profile, Account, More, and Log Out sections.
class MoreView extends GetView<MoreController> {
  const MoreView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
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
                context.h(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Obx(
                    () => controller.profileLoadFailed.value
                        ? RefreshError(onRetry: controller.loadProfile)
                        : const SizedBox.shrink(),
                  ),
                  Text(
                    MoreStrings.get('more_title'),
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: context.sp(20),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: context.h(16)),
                  _ProfileHeaderCard(controller: controller),
                  SizedBox(height: context.h(16)),
                  _SectionCard(
                    title: MoreStrings.get('more_section_profile'),
                    children: [
                      _MoreTile(
                        icon: Icons.person_outline_rounded,
                        title: MoreStrings.get('more_personal_details'),
                        subtitle: MoreStrings.get('more_personal_details_sub'),
                        onTap: () {
                          controller.prepareProfileForm();
                          Get.toNamed(AppRoutes.profileUpdate);
                        },
                      ),
                      SizedBox(height: context.h(10)),
                      _MoreTile(
                        icon: Icons.public_rounded,
                        title: MoreStrings.get('more_change_region'),
                        subtitle: MoreStrings.get('more_change_region_sub'),
                        onTap: () {
                          controller.loadRegions();
                          Get.toNamed(AppRoutes.selectContinental);
                        },
                      ),
                      SizedBox(height: context.h(10)),
                      Obx(
                        () => _MoreTile(
                          icon: Icons.language_rounded,
                          title: CommonStrings.get('language'),
                          subtitle: CommonStrings.get(
                            Get.find<LanguageController>().code.value == 'es'
                                ? 'spanish'
                                : 'english',
                          ),
                          onTap: showLanguageSelector,
                        ),
                      ),
                      SizedBox(height: context.h(10)),
                      _MoreTile(
                        icon: Icons.person_outline_rounded,
                        title: MoreStrings.get('more_children'),
                        subtitle: MoreStrings.get('more_children_sub'),
                        onTap: () => Get.toNamed(AppRoutes.yourChildren),
                      ),
                    ],
                  ),
                  SizedBox(height: context.h(16)),
                  _SectionCard(
                    title: MoreStrings.get('more_section_account'),
                    children: [
                      _MoreTile(
                        icon: Icons.sync_rounded,
                        title: MoreStrings.get('more_change_password'),
                        subtitle: MoreStrings.get('more_change_password_sub'),
                        onTap: () => Get.toNamed(AppRoutes.changePassword),
                      ),
                      SizedBox(height: context.h(10)),
                      _MoreTile(
                        icon: Icons.delete_outline_rounded,
                        title: MoreStrings.get('more_delete_account'),
                        subtitle: MoreStrings.get('more_delete_account_sub'),
                        onTap: controller.confirmDeleteAccount,
                      ),
                    ],
                  ),
                  SizedBox(height: context.h(16)),
                  _SectionCard(
                    title: MoreStrings.get('more_section_more'),
                    children: [
                      _MoreTile(
                        icon: Icons.description_outlined,
                        title: MoreStrings.get('more_about_us'),
                        subtitle: MoreStrings.get('more_about_us_sub'),
                        onTap: () {
                          controller.loadPage(AboutUsView.slug);
                          Get.toNamed(AppRoutes.aboutUs);
                        },
                      ),
                      SizedBox(height: context.h(10)),
                      _MoreTile(
                        icon: Icons.assignment_outlined,
                        title: MoreStrings.get('more_terms'),
                        subtitle: MoreStrings.get('more_terms_sub'),
                        onTap: () {
                          controller.loadPage(TermsConditionsView.slug);
                          Get.toNamed(AppRoutes.termsConditions);
                        },
                      ),
                      SizedBox(height: context.h(10)),
                      _MoreTile(
                        icon: Icons.privacy_tip_outlined,
                        title: MoreStrings.get('more_privacy'),
                        subtitle: MoreStrings.get('more_privacy_sub'),
                        onTap: () {
                          controller.loadPage(PrivacyPolicyView.slug);
                          Get.toNamed(AppRoutes.privacyPolicy);
                        },
                      ),
                      SizedBox(height: context.h(10)),
                      _MoreTile(
                        icon: Icons.help_outline_rounded,
                        title: MoreStrings.get('more_faqs'),
                        subtitle: MoreStrings.get('more_faqs_sub'),
                        onTap: () {
                          controller.loadFaqs();
                          Get.toNamed(AppRoutes.faqs);
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: context.h(16)),
                  _LogoutButton(onTap: controller.logOut),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.controller});

  final MoreController controller;

  @override
  Widget build(BuildContext context) {
    final avatarSize = context.w(52);
    return Container(
      padding: EdgeInsets.all(context.w(14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.w(14)),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: avatarSize / 2,
            backgroundColor: AppColors.iconSurface,
            child: ClipOval(
              child: Obx(
                () => AppNetworkImage(
                  url: controller.avatarUrl.value,
                  fallbackIcon: Icons.person_rounded,
                  width: avatarSize,
                  height: avatarSize,
                ),
              ),
            ),
          ),
          SizedBox(width: context.w(14)),
          Expanded(
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.userName.value,
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: context.sp(16),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: context.h(2)),
                  Text(
                    controller.userEmail.value,
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: context.sp(12.5),
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              Get.toNamed(AppRoutes.subscriptionPricing);
            },
            child: Obx(
              () => Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.w(14),
                  vertical: context.h(6),
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(context.w(16)),
                ),
                child: Text(
                  controller.currentPlanName.value,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.w(14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.w(16)),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: context.sp(14),
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: context.h(12)),
          ...children,
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = context.w(12);
    return Material(
      color: const Color(0xFFF9F7F4),
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.w(12),
            vertical: context.h(12),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: context.w(18),
                backgroundColor: const Color(0xFFEDEAE3),
                child: Icon(
                  icon,
                  size: context.sp(18),
                  color: AppColors.primary,
                ),
              ),
              SizedBox(width: context.w(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(13.5),
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: context.h(2)),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(11.5),
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: context.sp(20),
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = context.w(12);
    return Material(
      color: const Color(0xFFF6E6E4),
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.w(14),
            vertical: context.h(12),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: AppColors.error.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: context.w(16),
                backgroundColor: const Color(0xFFECEAE6),
                child: Icon(
                  Icons.logout_rounded,
                  size: context.sp(16),
                  color: AppColors.error,
                ),
              ),
              SizedBox(width: context.w(12)),
              Text(
                MoreStrings.get('more_log_out'),
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
