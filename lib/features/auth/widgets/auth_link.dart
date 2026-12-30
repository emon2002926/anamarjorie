import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/util/screen_size.dart';

/// A line of text that opens something, with room for a finger around it.
class AuthLink extends StatelessWidget {
  const AuthLink({
    super.key,
    required this.label,
    required this.fontSize,
    required this.onTap,
    this.alignment = Alignment.center,
  });

  final String label;
  final double fontSize;
  final VoidCallback onTap;

  /// Where the words sit in the room that can be tapped.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: AppColors.primary,
      alignment: alignment,
      minimumSize: const Size(48, 44),
      padding: EdgeInsets.symmetric(horizontal: context.w(5)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
      ),
    ),
    child: Text(label),
  );
}
