import 'package:flutter/material.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/util/screen_size.dart';

/// Shared footer tagline displayed at the bottom of auth screens.
class AuthTaglineFooter extends StatelessWidget {
  const AuthTaglineFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AuthStrings.get('tagline'),
          style: TextStyle(
            fontSize: context.sp(13),
            letterSpacing: 1.2,
            color: AppColors.primary,
          ),
        ),
        SizedBox(height: context.h(8)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _line(context),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.w(10)),
              child: Icon(
                Icons.eco_outlined,
                size: context.sp(16),
                color: AppColors.primary,
              ),
            ),
            _line(context),
          ],
        ),
      ],
    );
  }

  // Darker than a field's border, which is lost on the wall.
  Widget _line(BuildContext context) => Container(
    width: context.w(56),
    height: 1,
    color: AppColors.primary.withValues(alpha: 0.3),
  );
}
