import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/util/screen_size.dart';
import 'warm_panel.dart';

/// One card of settings, under a title if it has one.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, this.title, required this.rows});

  final String? title;
  final List<SettingsRow> rows;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: EdgeInsets.only(left: context.w(4), bottom: context.h(8)),
            child: Text(
              title,
              style: TextStyle(
                fontFamily: AppFonts.title,
                fontSize: context.sp(19),
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        WarmPanel(
          child: Column(
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: context.w(64),
                    endIndent: context.w(16),
                    color: AppColors.warmBorder,
                  ),
                row,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.value = '',
  });

  final IconData icon;
  final String title;

  /// What is set now, on the right.
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.w(14),
          vertical: context.h(11),
        ),
        child: Row(
          children: [
            Container(
              width: context.w(38),
              height: context.w(38),
              decoration: const BoxDecoration(
                color: AppColors.warmTintStrong,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: context.sp(20), color: AppColors.warm),
            ),
            SizedBox(width: context.w(12)),
            Expanded(
              flex: 3,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: context.sp(16.5),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (value.isNotEmpty)
              Expanded(
                flex: 2,
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: context.sp(15),
                    color: AppColors.warmMuted,
                  ),
                ),
              ),
            SizedBox(width: context.w(2)),
            Icon(
              Icons.chevron_right_rounded,
              size: context.sp(21),
              color: AppColors.warm,
            ),
          ],
        ),
      ),
    );
  }
}
