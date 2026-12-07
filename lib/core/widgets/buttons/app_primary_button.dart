import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../util/screen_size.dart';

/// Pill-shaped gradient CTA (brand primaryLight → primaryDark), label uppercased.
/// Use [AppButton] for a flat / loading button.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = context.w(32);
    return SizedBox(
      width: double.infinity,
      height: context.h(54),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryLight,
              AppColors.primaryDark,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryShadow.withValues(alpha: 0.22),
              blurRadius: context.w(12),
              offset: Offset(0, context.h(4)),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(radius),
            child: Center(
              child: Text(
                label.toUpperCase(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.4,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
