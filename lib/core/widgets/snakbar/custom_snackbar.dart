import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';

import '../../constants/app_colors.dart';

/// The app's one style for messages: a dark bar above the bottom bar, where
/// only the small icon tells a success from a problem.
class CustomSnackBar {
  CustomSnackBar._();

  static void _show(
    String message, {
    required Color iconColor,
    required IconData icon,
    required Duration duration,
    SnackBarAction? action,
  }) {
    final ctx = Get.context;
    if (ctx == null) {
      return;
    }

    final snack = SnackBar(
      content: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: AppColors.toast,
      duration: duration,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      action: action,
      // Flutter would keep a message with a button open until it is tapped.
      persist: false,
    );

    ScaffoldMessenger.of(ctx)
      ..hideCurrentSnackBar()
      ..showSnackBar(snack);
  }

  static void success(
    String message, {
    Duration? duration,
    SnackBarAction? action,
  }) => _show(
    message,
    iconColor: AppColors.toastSuccess,
    icon: Icons.check_circle_rounded,
    duration: duration ?? const Duration(seconds: 3),
    action: action,
  );

  static void error(
    String message, {
    Duration? duration,
    SnackBarAction? action,
  }) => _show(
    message,
    iconColor: AppColors.toastError,
    icon: Icons.error_rounded,
    duration: duration ?? const Duration(seconds: 4),
    action: action,
  );

  static void warning(
    String message, {
    Duration? duration,
    SnackBarAction? action,
  }) => _show(
    message,
    iconColor: AppColors.toastInfo,
    icon: Icons.info_rounded,
    duration: duration ?? const Duration(seconds: 3),
    action: action,
  );

  static void info(
    String message, {
    Duration? duration,
    SnackBarAction? action,
  }) => _show(
    message,
    iconColor: AppColors.toastInfo,
    icon: Icons.info_rounded,
    duration: duration ?? const Duration(seconds: 3),
    action: action,
  );

  static void show(
    String message, {
    Duration? duration,
    SnackBarAction? action,
  }) => info(message, duration: duration, action: action);
}
