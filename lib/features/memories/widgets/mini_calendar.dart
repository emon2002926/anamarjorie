import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/memories_strings.dart';

import '../../../core/constants/app_colors.dart';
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

  @override
  Widget build(BuildContext context) {
    final today = AppDate.today();
    final first = MemoriesController.firstCalendarDay;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.w(16)),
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
          final canGoBack = DateTime(
            month.year,
            month.month,
          ).isAfter(DateTime(first.year, first.month));
          final canGoForward = DateTime(
            month.year,
            month.month,
          ).isBefore(DateTime(today.year, today.month));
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
                  _NavButton(
                    icon: Icons.chevron_left_rounded,
                    enabled: canGoBack,
                    onTap: () => controller.loadMonth(
                      DateTime(month.year, month.month - 1),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      MemoriesStrings.monthTitle(month),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  _NavButton(
                    icon: Icons.chevron_right_rounded,
                    enabled: canGoForward,
                    onTap: () => controller.loadMonth(
                      DateTime(month.year, month.month + 1),
                    ),
                  ),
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
                            fontFamily: 'Georgia',
                            fontSize: context.sp(11),
                            color: AppColors.textHint,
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: context.w(6),
                    height: context.w(6),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: context.w(6)),
                  Text(
                    MemoriesStrings.get('calendar_memory_saved'),
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: context.sp(10.5),
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(width: context.w(14)),
                  Icon(
                    Icons.favorite_rounded,
                    size: context.sp(11),
                    color: AppColors.error,
                  ),
                  SizedBox(width: context.w(4)),
                  Text(
                    MemoriesStrings.get('calendar_favorite'),
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: context.sp(10.5),
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Obx(() {
                final day = _selected.value;
                if (day == null) return const SizedBox.shrink();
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

  Widget _dayCell(
    BuildContext context,
    DateTime month,
    int day,
    int daysInMonth,
    DateTime today,
    Map<int, dynamic> entries,
  ) {
    final size = context.w(38);
    if (day < 1 || day > daysInMonth) return SizedBox(height: size);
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
        height: size,
        child: Center(
          child: Container(
            width: size * 0.84,
            height: size * 0.84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? AppColors.primary
                  : (hasMemory ? AppColors.creamDark : null),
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
                    fontFamily: 'Georgia',
                    fontSize: context.sp(13),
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
                            color: AppColors.error,
                          )
                        : Container(
                            width: context.w(4),
                            height: context.w(4),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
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
  const _NavButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: EdgeInsets.all(context.w(4)),
        child: Icon(
          icon,
          size: context.sp(24),
          color: enabled
              ? AppColors.textPrimary
              : AppColors.textHint.withValues(alpha: 0.4),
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
                      '${MemoriesStrings.longDate(date)}\n${MemoriesStrings.get('calendar_no_memory')}',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(12),
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onWrite,
                    child: Text(
                      MemoriesStrings.get('calendar_add'),
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(13),
                        color: AppColors.primary,
                      ),
                    ),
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
                        url: e.thumbnailUrl,
                        fallbackAsset: 'assets/memoryBackground.png',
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
                            fontFamily: 'Georgia',
                            fontSize: context.sp(10.5),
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
                            fontFamily: 'Georgia',
                            fontSize: context.sp(12.5),
                            fontStyle: FontStyle.italic,
                            color: AppColors.textPrimary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onFavorite,
                    child: Padding(
                      padding: EdgeInsets.all(context.w(4)),
                      child: Icon(
                        e.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: context.sp(20),
                        color: e.isFavorite
                            ? AppColors.error
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
