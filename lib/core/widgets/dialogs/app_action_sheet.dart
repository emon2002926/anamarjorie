import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../util/screen_size.dart';

/// One line of [showAppActionSheet].
class AppAction {
  const AppAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;

  /// Null shows the line as not possible right now.
  final VoidCallback? onTap;

  /// Red, for things that cannot be undone.
  final bool destructive;
}

/// The menu behind a "…" button: slides up from the bottom, and closes before
/// the chosen action runs.
void showAppActionSheet(BuildContext context, List<AppAction> actions) {
  Get.bottomSheet(
    SafeArea(
      child: Padding(
        padding: EdgeInsets.all(context.w(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [for (final action in actions) _line(context, action)],
        ),
      ),
    ),
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
  );
}

Widget _line(BuildContext context, AppAction action) {
  final color = action.destructive ? AppColors.error : AppColors.textPrimary;
  return ListTile(
    enabled: action.onTap != null,
    iconColor: color,
    textColor: color,
    leading: Icon(action.icon),
    title: Text(
      action.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: context.sp(16.5), fontWeight: FontWeight.w600),
    ),
    onTap: () {
      Get.back();
      action.onTap?.call();
    },
  );
}
