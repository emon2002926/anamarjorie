import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/nav_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/image/user_avatar.dart';
import '../controllers/base_screen_controller.dart';

/// Top of a tab: its name, an optional button, and the user's photo, which
/// opens the profile. Tabs have no back arrow: the bar below switches them.
class TabHeader extends StatelessWidget {
  const TabHeader({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.pagePadding,
        context.h(12),
        context.pagePadding,
        context.h(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppFonts.title,
                fontSize: context.sp(28),
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          ?action,
          const ProfileAvatar(),
        ],
      ),
    );
  }
}

/// The user's photo; opens the Profile tab.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: NavStrings.get('profile'),
    padding: EdgeInsets.zero,
    onPressed: () => Get.find<BaseScreenController>().selectTab(
      BaseScreenController.profileTab,
    ),
    icon: UserAvatar(size: context.w(46)),
  );
}
