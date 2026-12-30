import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_fonts.dart';
import '../../util/screen_size.dart';

/// The app's one style for questions: a title, a short text, and two buttons
/// side by side. [AppDialog.confirm] asks a plain yes / no question.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.onConfirm,
    this.onCancel,
    this.destructive = false,
    this.isBusy = false,
    this.child,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final VoidCallback onConfirm;

  /// Closes the dialog when not given.
  final VoidCallback? onCancel;

  /// Red confirm button, for things that cannot be undone.
  final bool destructive;

  /// Shows a spinner on the confirm button and ignores taps.
  final bool isBusy;

  /// Shown between the text and the buttons, e.g. a password field.
  final Widget? child;

  /// True only when the user tapped [confirmLabel]. Without [dismissible] it stays
  /// until one of the buttons is tapped.
  static Future<bool> confirm({
    required String title,
    required String message,
    required String confirmLabel,
    required String cancelLabel,
    bool destructive = false,
    bool dismissible = true,
  }) async {
    final answer = await Get.dialog<bool>(
      PopScope(
        canPop: dismissible,
        child: AppDialog(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
          cancelLabel: cancelLabel,
          destructive: destructive,
          onConfirm: () => Get.back(result: true),
          onCancel: () => Get.back(result: false),
        ),
      ),
      barrierDismissible: dismissible,
    );
    return answer ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : AppColors.primary;
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: context.w(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(context.w(22)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: AppFonts.title,
                  fontSize: context.sp(20),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: context.h(8)),
              Text(
                message,
                style: TextStyle(
                  fontSize: context.sp(15.5),
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              if (child != null) ...[SizedBox(height: context.h(16)), child!],
              SizedBox(height: context.h(20)),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isBusy
                          ? null
                          : onCancel ?? () => Navigator.of(context).pop(),
                      child: _label(cancelLabel),
                    ),
                  ),
                  SizedBox(width: context.w(12)),
                  Expanded(
                    child: FilledButton(
                      onPressed: isBusy ? null : onConfirm,
                      style: FilledButton.styleFrom(
                        backgroundColor: color,
                        disabledBackgroundColor: color.withValues(alpha: 0.7),
                      ),
                      child: isBusy
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : _label(confirmLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Long words shrink instead of breaking in two.
  Widget _label(String text) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}
