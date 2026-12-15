import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../controllers/more_controller.dart';
import 'legal_info_view.dart';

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
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              context.pagePadding,
              context.h(12),
              context.pagePadding,
              context.h(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'More',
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
                  title: 'Profile',
                  children: [
                    _MoreTile(
                      icon: Icons.person_outline_rounded,
                      title: 'Personal Details',
                      subtitle: 'Name, email and profile information',
                      onTap: () {
                        controller.prepareProfileForm();
                        Get.toNamed(AppRoutes.profileUpdate);
                      },
                    ),
                    SizedBox(height: context.h(10)),
                    _MoreTile(
                      icon: Icons.public_rounded,
                      title: 'Change Region',
                      subtitle: 'Choose the region for your daily pages',
                      onTap: () {
                        controller.loadRegions();
                        Get.toNamed(AppRoutes.selectContinental);
                      },
                    ),
                    SizedBox(height: context.h(10)),
                    _MoreTile(
                      icon: Icons.person_outline_rounded,
                      title: 'Children',
                      subtitle: 'Enter your children name',
                      onTap: () => Get.toNamed(AppRoutes.yourChildren),
                    ),
                  ],
                ),
                SizedBox(height: context.h(16)),
                _SectionCard(
                  title: 'Account',
                  children: [
                    _MoreTile(
                      icon: Icons.sync_rounded,
                      title: 'Change Password',
                      subtitle: 'Update your sign-in password',
                      onTap: () => Get.toNamed(AppRoutes.changePassword),
                    ),
                    SizedBox(height: context.h(10)),
                    _MoreTile(
                      icon: Icons.delete_outline_rounded,
                      title: 'Delete Account',
                      subtitle: 'Permanently remove your account',
                      onTap: controller.confirmDeleteAccount,
                    ),
                  ],
                ),
                SizedBox(height: context.h(16)),
                _SectionCard(
                  title: 'More',
                  children: [
                    _NotificationTile(controller: controller),
                    SizedBox(height: context.h(10)),
                    _MoreTile(
                      icon: Icons.description_outlined,
                      title: 'About Us',
                      subtitle: 'Discover our story and mission.',
                      onTap: () {
                        controller.loadPage(AboutUsView.slug);
                        Get.toNamed(AppRoutes.aboutUs);
                      },
                    ),
                    SizedBox(height: context.h(10)),
                    _MoreTile(
                      icon: Icons.assignment_outlined,
                      title: 'Terms & Conditions',
                      subtitle: 'The rules for using the app',
                      onTap: () {
                        controller.loadPage(TermsConditionsView.slug);
                        Get.toNamed(AppRoutes.termsConditions);
                      },
                    ),
                    SizedBox(height: context.h(10)),
                    _MoreTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      subtitle: 'How we protect your memories',
                      onTap: () {
                        controller.loadPage(PrivacyPolicyView.slug);
                        Get.toNamed(AppRoutes.privacyPolicy);
                      },
                    ),
                    SizedBox(height: context.h(10)),
                    _MoreTile(
                      icon: Icons.help_outline_rounded,
                      title: "Faq's",
                      subtitle: 'Answers to common questions',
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
              controller.loadPlans();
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

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.controller});

  final MoreController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w(12),
        vertical: context.h(10),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F7F4),
        borderRadius: BorderRadius.circular(context.w(12)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: context.w(18),
            backgroundColor: const Color(0xFFEDEAE3),
            child: Icon(
              Icons.notifications_none_rounded,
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
                  'Notification Preferences',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: context.sp(13.5),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: context.h(2)),
                Text(
                  'Daily reminder to write your page',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: context.sp(11.5),
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Obx(
            () => Switch(
              value: controller.notificationsEnabled.value,
              onChanged: controller.toggleNotifications,
              activeThumbColor: AppColors.primary,
            ),
          ),
        ],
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
                'Log Out',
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
