import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/util/screen_size.dart';

/// One flat card of settings under a small title.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.rows});

  final String title;
  final List<SettingsRow> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: context.w(4), bottom: context.h(8)),
          child: Text(
            title,
            style: TextStyle(
              fontSize: context.sp(14.5),
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Material(
          color: AppColors.paper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.w(18)),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) Divider(indent: context.w(58)),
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
          vertical: context.h(10),
        ),
        child: Row(
          children: [
            Container(
              width: context.w(32),
              height: context.w(32),
              decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(context.w(10)),
              ),
              child: Icon(icon, size: context.sp(18), color: AppColors.primary),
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
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            SizedBox(width: context.w(2)),
            Icon(
              Icons.chevron_right_rounded,
              size: context.sp(21),
              color: AppColors.primaryLight,
            ),
          ],
        ),
      ),
    );
  }
}
