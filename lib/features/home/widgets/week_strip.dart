import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/home_strings.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/screen_size.dart';
import '../controllers/home_controller.dart';

/// Monday to Sunday with a tick for every day that is written. Tapping a day
/// up to today opens its page.
class WeekStrip extends GetView<HomeController> {
  const WeekStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w(8),
        vertical: context.h(6),
      ),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(context.w(18)),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Obx(
        () => Row(
          children: [
            for (final day in controller.week)
              Expanded(
                child: _WeekDay(
                  day: day,
                  isWritten: controller.isWritten(day),
                  onTap: day.isAfter(AppDate.today())
                      ? null
                      : () => controller.openDay(day),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({required this.day, required this.isWritten, this.onTap});

  final DateTime day;
  final bool isWritten;

  /// Null for the days still to come.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isToday = AppDate.sameDay(day, AppDate.today());
    return Semantics(
      button: onTap != null,
      label: HomeStrings.get(isWritten ? 'day_written' : 'day_empty', {
        'date': AppDate.friendly(day),
      }),
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: context.h(4)),
          child: Column(
            children: [
              Text(
                MemoriesStrings.weekdayInitial(day.weekday),
                style: TextStyle(
                  fontSize: context.sp(12.5),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: context.h(4)),
              Container(
                width: context.w(36),
                height: context.w(36),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isToday
                      ? AppColors.primary
                      : isWritten
                      ? AppColors.tintStrong
                      : null,
                  border: onTap != null && !isToday && !isWritten
                      ? Border.all(color: AppColors.border)
                      : null,
                ),
                child: isWritten
                    ? Icon(
                        Icons.check_rounded,
                        size: context.sp(20),
                        color: isToday ? Colors.white : AppColors.primary,
                      )
                    : Text(
                        '${day.day}',
                        style: TextStyle(
                          fontFamily: AppFonts.title,
                          fontSize: context.sp(15.5),
                          fontWeight: isToday
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: isToday
                              ? Colors.white
                              : onTap == null
                              ? AppColors.textHint.withValues(alpha: 0.7)
                              : AppColors.textPrimary,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
