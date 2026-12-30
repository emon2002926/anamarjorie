import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/favorite_strings.dart';
import '../../../core/constants/strings/memories_strings.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../models/day_model.dart';
import '../controllers/memories_controller.dart';

/// Month calendar shown inline on the Memories page. Tap a day to preview
/// its memory; the preview opens the editor.
class MiniCalendar extends StatefulWidget {
  const MiniCalendar({super.key, required this.controller});

  final MemoriesController controller;

  @override
  State<MiniCalendar> createState() => _MiniCalendarState();
}

class _MiniCalendarState extends State<MiniCalendar> {
  MemoriesController get controller => widget.controller;

  /// Day whose memory is previewed under the calendar.
  final Rxn<DateTime> _selected = Rxn<DateTime>();

  late final Worker _monthWorker;

  @override
  void initState() {
    super.initState();
    // Only the open month's memories are known: a day of another month would
    // look as if it had none.
    _monthWorker = ever<DateTime>(
      controller.visibleMonth,
      (_) => _selected.value = null,
    );
  }

  @override
  void dispose() {
    _monthWorker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = AppDate.today();
    final first = MemoriesController.firstCalendarDay;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(context.w(18)),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.w(12),
          context.h(10),
          context.w(12),
          context.h(12),
        ),
        child: Obx(() {
          final month = controller.visibleMonth.value;
          final entries = {for (final e in controller.memories) e.date.day: e};
          final lead = DateTime(month.year, month.month, 1).weekday - 1;
          final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
          final cells = lead + daysInMonth;
          final rows = (cells / 7).ceil();

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _jump(month, -12, first, today),
                  _jump(month, -1, first, today),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        AppDate.monthTitle(month),
                        style: TextStyle(
                          fontFamily: AppFonts.title,
                          fontSize: context.sp(17),
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  _jump(month, 1, first, today),
                  _jump(month, 12, first, today),
                ],
              ),
              SizedBox(height: context.h(6)),
              Row(
                children: [
                  for (var wd = 1; wd <= 7; wd++)
                    Expanded(
                      child: Center(
                        child: Text(
                          MemoriesStrings.weekdayInitial(wd),
                          style: TextStyle(
                            fontSize: context.sp(13),
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: context.h(4)),
              for (var r = 0; r < rows; r++)
                Row(
                  children: [
                    for (var c = 0; c < 7; c++)
                      Expanded(
                        child: _dayCell(
                          context,
                          month,
                          r * 7 + c - lead + 1,
                          daysInMonth,
                          today,
                          entries,
                        ),
                      ),
                  ],
                ),
              SizedBox(height: context.h(8)),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: context.w(14),
                children: [
                  _legend(
                    context,
                    Icon(
                      Icons.circle,
                      size: context.sp(7),
                      color: AppColors.primary,
                    ),
                    'calendar_memory_saved',
                  ),
                  _legend(
                    context,
                    Icon(
                      Icons.favorite_rounded,
                      size: context.sp(12),
                      color: AppColors.heart,
                    ),
                    'calendar_favorite',
                  ),
                ],
              ),
              Obx(() {
                final day = _selected.value;
                if (day == null || !controller.monthKnown) {
                  return const SizedBox.shrink();
                }
                final entry = controller.memories.firstWhereOrNull(
                  (e) => AppDate.sameDay(e.date, day),
                );
                return _DayPreview(
                  date: day,
                  entry: entry,
                  onFavorite: entry == null
                      ? null
                      : () => controller.toggleFavorite(entry),
                  onWrite: () => controller.openMemoryDetail(date: day),
                  onOpen: () => controller.openMemoryDetail(entry: entry),
                );
              }),
            ],
          );
        }),
      ),
    );
  }

  Widget _legend(BuildContext context, Widget mark, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      mark,
      SizedBox(width: context.w(5)),
      Flexible(
        child: Text(
          MemoriesStrings.get(label),
          style: TextStyle(
            fontSize: context.sp(13),
            color: AppColors.textSecondary,
          ),
        ),
      ),
    ],
  );

  /// Arrow that moves [months], as far as the calendar goes: a year back from
  /// March 2024 stops at January 2024.
  Widget _jump(DateTime month, int months, DateTime first, DateTime today) {
    var target = DateTime(month.year, month.month + months);
    final firstMonth = DateTime(first.year, first.month);
    final lastMonth = DateTime(today.year, today.month);
    if (target.isBefore(firstMonth)) target = firstMonth;
    if (target.isAfter(lastMonth)) target = lastMonth;
    final enabled = target != DateTime(month.year, month.month);
    return _NavButton(
      icon: switch (months) {
        -12 => Icons.keyboard_double_arrow_left_rounded,
        -1 => Icons.chevron_left_rounded,
        1 => Icons.chevron_right_rounded,
        _ => Icons.keyboard_double_arrow_right_rounded,
      },
      tooltip: AppDate.monthTitle(target),
      onTap: enabled ? () => controller.loadMonth(target) : null,
    );
  }

  Widget _dayCell(
    BuildContext context,
    DateTime month,
    int day,
    int daysInMonth,
    DateTime today,
    Map<int, dynamic> entries,
  ) {
    final size = context.w(38);
    // The row is higher than the circle on a small phone, for the finger.
    final row = math.max(size, 42.0);
    if (day < 1 || day > daysInMonth) return SizedBox(height: row);
    final date = DateTime(month.year, month.month, day);
    final isFuture = date.isAfter(today);
    final isToday = AppDate.sameDay(date, today);
    final entry = entries[day];
    final hasMemory = entry != null;
    final isFavorite = hasMemory && entry.isFavorite == true;
    final isSelected =
        _selected.value != null && AppDate.sameDay(_selected.value!, date);

    final textColor = isFuture
        ? AppColors.textHint.withValues(alpha: 0.45)
        : AppColors.textPrimary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isFuture ? null : () => _selected.value = date,
      child: SizedBox(
        height: row,
        child: Center(
          child: Container(
            width: size * 0.84,
            height: size * 0.84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? AppColors.primary
                  : (hasMemory ? AppColors.tintStrong : null),
              border: isToday
                  ? Border.all(color: AppColors.primary, width: 1.4)
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    fontFamily: AppFonts.title,
                    fontSize: context.sp(15),
                    fontWeight: hasMemory ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? Colors.white : textColor,
                  ),
                ),
                if (hasMemory)
                  Positioned(
                    bottom: 2,
                    child: isFavorite
                        ? Icon(
                            Icons.favorite_rounded,
                            size: context.sp(8),
                            color: isSelected ? Colors.white : AppColors.heart,
                          )
                        : Container(
                            width: context.w(4),
                            height: context.w(4),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;

  /// The month it goes to.
  final String tooltip;

  /// Null at the end of the calendar.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        // Big enough for a finger also on a small phone.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
          child: Padding(
            padding: EdgeInsets.all(context.w(7)),
            child: Icon(
              icon,
              size: context.sp(24),
              color: onTap != null
                  ? AppColors.textPrimary
                  : AppColors.textHint.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact view of one day's memory, shown inside the calendar card.
class _DayPreview extends StatelessWidget {
  const _DayPreview({
    required this.date,
    required this.entry,
    required this.onFavorite,
    required this.onWrite,
    required this.onOpen,
  });

  final DateTime date;
  final EntryModel? entry;
  final VoidCallback? onFavorite;
  final VoidCallback onWrite;

  /// Tap on a saved memory: open its details.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final size = context.w(64);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: e == null ? null : onOpen,
      child: Container(
        margin: EdgeInsets.only(top: context.h(10)),
        padding: EdgeInsets.all(context.w(8)),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(context.w(12)),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: e == null
            ? Row(
                children: [
                  Expanded(
                    child: Text(
                      '${AppDate.long(date)}\n${MemoriesStrings.get('calendar_no_memory')}',
                      style: TextStyle(
                        fontSize: context.sp(14.5),
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onWrite,
                    child: Text(MemoriesStrings.get('calendar_add')),
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(context.w(8)),
                    child: SizedBox(
                      width: size,
                      height: size,
                      child: AppNetworkImage(
                        url: e.backgroundThumbnailUrl,
                        placeholderColor: AppColors.creamDark,
                      ),
                    ),
                  ),
                  SizedBox(width: context.w(10)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.formattedDate,
                          style: TextStyle(
                            fontSize: context.sp(13),
                            color: AppColors.textHint,
                          ),
                        ),
                        SizedBox(height: context.h(2)),
                        Text(
                          e.note.isEmpty
                              ? MemoriesStrings.get('calendar_photo_memory')
                              : e.note,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppFonts.title,
                            fontSize: context.sp(15),
                            fontStyle: FontStyle.italic,
                            color: AppColors.textPrimary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // A near miss would open the memory: a full-size button.
                  IconButton(
                    tooltip: FavoriteStrings.get(
                      e.isFavorite ? 'favorite_remove' : 'favorite_add',
                    ),
                    onPressed: onFavorite,
                    alignment: Alignment.topRight,
                    padding: EdgeInsets.all(context.w(4)),
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    icon: Icon(
                      e.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: context.sp(20),
                      color: e.isFavorite
                          ? AppColors.heart
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
