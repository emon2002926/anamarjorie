import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';

import '../../../core/constants/strings/memories_strings.dart';

import '../../../core/util/app_date.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../base_screen/widgets/tab_header.dart';
import '../controllers/memories_controller.dart';
import '../widgets/day_card.dart';
import '../widgets/memory_card.dart';
import '../widgets/mini_calendar.dart';

/// Stateless Memories tab view matching the Memories design.
class MemoriesView extends GetView<MemoriesController> {
  const MemoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = context.isTabletDevice ? 3 : 2;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.maxContentWidth),
          child: Column(
            children: [
              TabHeader(
                title: MemoriesStrings.get('memories_title'),
                action: IconButton(
                  tooltip: MemoriesStrings.get('memories_calendar'),
                  onPressed: controller.calendarOpen.toggle,
                  icon: Icon(
                    Icons.calendar_month_outlined,
                    size: context.sp(25),
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  context.pagePadding,
                  0,
                  context.pagePadding,
                  context.h(8),
                ),
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: _MonthDropdown(),
                ),
              ),
              Expanded(
                child: PullToRefresh(
                  onRefresh: controller.loadMonth,
                  child: CustomScrollView(
                    physics: PullToRefresh.physics,
                    slivers: [
                      Obx(
                        () => SliverToBoxAdapter(
                          child:
                              controller.loadFailed.value &&
                                  controller.memories.isNotEmpty
                              ? Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: context.pagePadding,
                                  ),
                                  child: RefreshError(
                                    onRetry: controller.loadMonth,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Obx(
                          () => AnimatedSize(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            alignment: Alignment.topCenter,
                            child: controller.calendarOpen.value
                                ? Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      context.pagePadding,
                                      context.h(4),
                                      context.pagePadding,
                                      context.h(12),
                                    ),
                                    child: MiniCalendar(controller: controller),
                                  )
                                : const SizedBox(width: double.infinity),
                          ),
                        ),
                      ),
                      Obx(() {
                        if (controller.memories.isEmpty) {
                          return SliverFillRemaining(
                            hasScrollBody: false,
                            child: _EmptyMemories(
                              isLoading: controller.isLoading.value,
                              failed: controller.loadFailed.value,
                              onRetry: controller.loadMonth,
                              onCreate: () => controller.openMemoryDetail(),
                            ),
                          );
                        }
                        return SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            context.pagePadding,
                            context.h(4),
                            context.pagePadding,
                            context.h(24),
                          ),
                          sliver: SliverGrid.builder(
                            itemCount: controller.memories.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  mainAxisSpacing: context.h(14),
                                  crossAxisSpacing: context.w(14),
                                  childAspectRatio: DayCard.aspectRatio,
                                ),
                            itemBuilder: (context, index) {
                              final entry = controller.memories[index];
                              return GestureDetector(
                                onTap: () =>
                                    controller.openMemoryDetail(entry: entry),
                                child: MemoryCard(
                                  entry: entry,
                                  onFavoriteTap: () =>
                                      controller.toggleFavorite(entry),
                                ),
                              );
                            },
                          ),
                        );
                      }),
                    ],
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

/// "December 2026 ▾" — expands / collapses the calendar under it.
class _MonthDropdown extends GetView<MemoriesController> {
  const _MonthDropdown();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: controller.calendarOpen.toggle,
      borderRadius: BorderRadius.circular(context.w(10)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.h(6)),
        child: Obx(
          () => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppDate.monthTitle(controller.visibleMonth.value),
                style: TextStyle(
                  fontSize: context.sp(16.5),
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(width: context.w(2)),
              Icon(
                controller.calendarOpen.value
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: context.sp(22),
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyMemories extends StatelessWidget {
  const _EmptyMemories({
    required this.isLoading,
    required this.failed,
    required this.onRetry,
    required this.onCreate,
  });

  final bool isLoading;
  final bool failed;
  final Future<void> Function() onRetry;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const DiaryLoading();
    }
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              failed ? Icons.cloud_off_rounded : Icons.auto_stories_outlined,
              size: context.sp(40),
              color: AppColors.primaryLight,
            ),
            SizedBox(height: context.h(12)),
            Text(
              failed
                  ? MemoriesStrings.get('memories_load_failed')
                  : MemoriesStrings.get('memories_empty'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(16),
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            SizedBox(height: context.h(8)),
            TextButton(
              onPressed: failed ? onRetry : onCreate,
              child: Text(
                failed
                    ? MemoriesStrings.get('memories_try_again')
                    : MemoriesStrings.get('memories_write_today'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
