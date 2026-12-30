import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/util/screen_size.dart';

/// The warm card that everything on Profile and its pages lies on.
class WarmPanel extends StatelessWidget {
  const WarmPanel({
    super.key,
    required this.child,
    this.onTap,
    this.isSelected = false,
    this.color = AppColors.warmCard,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Brown border, for the chosen one of several.
  final bool isSelected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.w(22));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppColors.warmShadow,
      ),
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: isSelected
              ? const BorderSide(color: AppColors.warm, width: 1.8)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? child : InkWell(onTap: onTap, child: child),
      ),
    );
  }
}
