import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../base_screen/widgets/offline_bar.dart';
import '../../../core/widgets/background/app_background.dart';
import '../controllers/memories_controller.dart';
import '../widgets/day_card.dart';
import '../widgets/diary_header.dart';
import '../widgets/memory_card.dart';
import '../widgets/mini_calendar.dart';
import '../widgets/week_strip.dart';

/// The diary of one child: this week, one month of memories with its calendar,
/// and the button for today's page.
class MemoriesView extends GetView<MemoriesController> {
  const MemoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // The memories pass under the button.
      extendBody: true,
      bottomNavigationBar: const _AddButton(),
      body: AppBackground(
        // The menu button is in that corner.
        twig: false,
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.maxContentWidth),
              child: Column(
                children: [
                  const DiaryHeader(),
                  const OfflineBar(),
                  Expanded(
                    child: PullToRefresh(
                      onRefresh: controller.loadMonth,
                      child: const _Memories(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Memories extends GetView<MemoriesController> {
  const _Memories();

  @override
  Widget build(BuildContext context) {
    final side = EdgeInsets.symmetric(horizontal: context.pagePadding);
    return CustomScrollView(
      physics: PullToRefresh.physics,
      slivers: [
        SliverPadding(
          padding: side.copyWith(top: context.h(4)),
          sliver: const SliverToBoxAdapter(child: WeekStrip()),
        ),
        SliverPadding(
          padding: side.copyWith(top: context.h(7), bottom: context.h(1)),
          sliver: const SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _MonthDropdown(),
                  ),
                ),
                _LookSwitch(),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: side,
          sliver: SliverToBoxAdapter(
            child: Obx(
              () =>
                  controller.loadFailed.value && controller.memories.isNotEmpty
                  ? RefreshError(onRetry: controller.loadMonth)
                  : const SizedBox.shrink(),
            ),
          ),
        ),
        SliverPadding(
          padding: side,
          sliver: SliverToBoxAdapter(
            child: Obx(
              () => AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                alignment: Alignment.topCenter,
                child: controller.calendarOpen.value
                    ? Padding(
                        padding: EdgeInsets.only(
                          top: context.h(4),
                          bottom: context.h(12),
                        ),
                        child: MiniCalendar(controller: controller),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ),
          ),
        ),
        Obx(
          () => SliverPadding(
            padding: side.copyWith(
              top: context.h(6),
              // The height of the button.
              bottom: MediaQuery.paddingOf(context).bottom + context.h(14),
            ),
            sliver: controller.memories.isEmpty
                ? const SliverToBoxAdapter(child: _NoMemories())
                : _cards(context),
          ),
        ),
      ],
    );
  }

  Widget _cards(BuildContext context) {
    final isTablet = context.isTabletDevice;
    final asList = controller.asList.value;
    return SliverGrid.builder(
      itemCount: controller.memories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: (asList ? 1 : 2) + (isTablet ? 1 : 0),
        mainAxisSpacing: context.h(14),
        crossAxisSpacing: context.w(14),
        childAspectRatio: DayCard.aspectRatio,
        // The day, two lines and what is inside, also with a bigger text size.
        mainAxisExtent: asList
            ? context.w(76) +
                  MediaQuery.textScalerOf(context).scale(context.sp(15)) * 5
            : null,
      ),
      itemBuilder: (context, index) {
        final entry = controller.memories[index];
        return MemoryCard(
          entry: entry,
          onTap: () => controller.openMemoryDetail(entry: entry),
          onFavoriteTap: () => controller.toggleFavorite(entry),
        );
      },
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
              Flexible(
                child: Text(
                  AppDate.monthTitle(controller.visibleMonth.value),
                  style: TextStyle(
                    fontSize: context.sp(17),
                    fontWeight: FontWeight.w700,
                    color: AppColors.warm,
                  ),
                ),
              ),
              SizedBox(width: context.w(2)),
              Icon(
                controller.calendarOpen.value
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: context.sp(24),
                color: AppColors.warm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grid or list.
class _LookSwitch extends GetView<MemoriesController> {
  const _LookSwitch();

  @override
  Widget build(BuildContext context) {
    // The buttons are 48 high for the finger, the pill is drawn lower.
    final extra = math.max(0.0, 48 - context.w(42)) / 2;
    return Stack(
      children: [
        Positioned.fill(
          top: extra,
          bottom: extra,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.warmPaper,
              borderRadius: BorderRadius.circular(context.w(24)),
              boxShadow: AppColors.warmShadow,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.w(2)),
          child: Obx(
            () => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _side(context, Icons.grid_view_rounded, 'memories_grid', false),
                _side(
                  context,
                  Icons.format_list_bulleted_rounded,
                  'memories_list',
                  true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _side(BuildContext context, IconData icon, String label, bool asList) {
    final isOn = controller.asList.value == asList;
    return Semantics(
      selected: isOn,
      child: IconButton(
        tooltip: MemoriesStrings.get(label),
        onPressed: () => controller.showAsList(asList),
        style: IconButton.styleFrom(
          backgroundColor: isOn ? AppColors.warm : null,
          fixedSize: Size(context.w(48), context.w(38)),
          minimumSize: Size.zero,
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        icon: Icon(
          icon,
          size: context.sp(20),
          color: isOn ? AppColors.white : AppColors.warm,
        ),
      ),
    );
  }
}

/// Opens today's page of the child.
class _AddButton extends GetView<MemoriesController> {
  const _AddButton();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      // The memories fade out before they reach the button.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.warmWall.withValues(alpha: 0),
            AppColors.warmWall.withValues(alpha: 0.96),
          ],
          stops: const [0, 0.45],
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: context.h(14)),
        child: Center(
          heightFactor: 1,
          child: Container(
            constraints: BoxConstraints(maxWidth: context.maxContentWidth),
            padding: EdgeInsets.fromLTRB(
              context.pagePadding,
              context.h(22),
              context.pagePadding,
              context.h(4),
            ),
            child: FilledButton.icon(
              onPressed: () => controller.openDay(AppDate.today()),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.warm,
                minimumSize: Size(double.infinity, context.h(54)),
                elevation: 4,
                shadowColor: AppColors.primaryShadow.withValues(alpha: 0.5),
                textStyle: TextStyle(
                  fontFamily: AppFonts.body,
                  fontSize: context.sp(16.5),
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: Icon(Icons.add_rounded, size: context.sp(24)),
              label: Text(MemoriesStrings.get('memories_add')),
            ),
          ),
        ),
      ),
    );
  }
}

/// The month is loading, could not be loaded, or has no memories.
class _NoMemories extends GetView<MemoriesController> {
  const _NoMemories();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.h(48)),
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: DiaryLoading());
        }
        final failed = controller.loadFailed.value;
        return Column(
          children: [
            Icon(
              failed ? Icons.cloud_off_rounded : Icons.auto_stories_outlined,
              size: context.sp(40),
              color: AppColors.warm,
            ),
            SizedBox(height: context.h(12)),
            Text(
              MemoriesStrings.get(
                failed ? 'memories_load_failed' : 'memories_empty',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(16),
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
            if (failed)
              TextButton(
                onPressed: controller.loadMonth,
                child: Text(MemoriesStrings.get('memories_try_again')),
              ),
          ],
        );
      }),
    );
  }
}
