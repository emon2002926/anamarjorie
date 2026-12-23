import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../util/screen_size.dart';

/// Small round button for the top corners of a page.
class AppRoundButton extends StatelessWidget {
  const AppRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;

  /// Also read aloud by screen readers.
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.paper,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: context.w(44),
            child: Icon(
              icon,
              size: context.sp(23),
              color: onTap == null ? AppColors.textHint : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// The back arrow of every page.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onTap});

  /// Closes the page when not given.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppRoundButton(
    icon: Icons.chevron_left_rounded,
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onTap: onTap ?? () => Navigator.of(context).maybePop(),
  );
}
