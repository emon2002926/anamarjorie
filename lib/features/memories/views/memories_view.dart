import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';

import '../../../core/constants/strings/memories_strings.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/widgets/image/user_avatar.dart';
import '../../../core/constants/app_colors.dart';
import '../../base_screen/controllers/base_screen_controller.dart';
import '../controllers/memories_controller.dart';
import '../widgets/memory_card.dart';
import '../widgets/mini_calendar.dart';

/// Stateless Memories tab view matching the Memories design.
class MemoriesView extends GetView<MemoriesController> {
  const MemoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = context.isTabletDevice ? 3 : 2;
    final avatarSize = context.w(40);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.maxContentWidth),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  context.w(12),
                  context.h(8),
                  context.pagePadding,
                  context.h(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        if (Get.isRegistered<BaseScreenController>()) {
                          Get.find<BaseScreenController>().selectTab(0);
                        } else {
                          Get.back();
                        }
                      },
                      icon: Icon(
                        Icons.chevron_left_rounded,
                        size: context.sp(28),
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      MemoriesStrings.get('memories_title'),
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(20),
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: MemoriesStrings.get('memories_open_day'),
                          onPressed: () => controller.pickDate(context),
                          icon: Icon(
                            Icons.calendar_month_outlined,
                            size: context.sp(24),
                            color: AppColors.textPrimary,
                          ),
                        ),
                        UserAvatar(size: avatarSize),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  context.pagePadding,
                  0,
                  context.pagePadding,
                  context.h(8),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _MonthDropdown(controller: controller),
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
                                  childAspectRatio: 0.84,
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
class _MonthDropdown extends StatelessWidget {
  const _MonthDropdown({required this.controller});

  final MemoriesController controller;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: 'Georgia',
      fontSize: context.sp(14),
      color: AppColors.textSecondary,
    );
    return Builder(
      builder: (anchor) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: controller.calendarOpen.toggle,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: context.h(4)),
          child: Obx(
            () => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(controller.monthTitle, style: style),
                SizedBox(width: context.w(2)),
                Icon(
                  controller.calendarOpen.value
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: context.sp(20),
                  color: AppColors.textSecondary,
                ),
              ],
            ),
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
                fontFamily: 'Georgia',
                fontSize: context.sp(14),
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
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: context.sp(14),
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
