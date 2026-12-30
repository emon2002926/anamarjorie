import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/common_strings.dart';
import '../../../core/constants/strings/gallery_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../controllers/gallery_controller.dart';
import '../widgets/gallery_choices.dart';
import '../widgets/gallery_header.dart';
import '../widgets/gallery_month.dart';

/// Every photo, video and recording of one child or all of them, by month.
class GalleryView extends GetView<GalleryController> {
  const GalleryView({super.key});

  static final _headerKeys = <String, GlobalKey>{};

  static GlobalKey _keyOf(String month) =>
      _headerKeys.putIfAbsent(month, GlobalKey.new);

  /// Opens only [month] and brings its name to the top.
  void _goTo(String month) {
    controller.goTo(month);
    // Once the others are closed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final header = _keyOf(month).currentContext;
      if (header == null || !header.mounted) return;
      Scrollable.ensureVisible(
        header,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.maxContentWidth),
          child: PullToRefresh(
            onRefresh: controller.load,
            child: _page(context),
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context) => CustomScrollView(
    physics: PullToRefresh.physics,
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    slivers: [
      SliverToBoxAdapter(child: GalleryHeader(onMonth: _goTo)),
      const SliverToBoxAdapter(child: KindTabs()),
      SliverToBoxAdapter(child: SizedBox(height: context.h(16))),
      const SliverToBoxAdapter(child: ChildChoice()),
      SliverToBoxAdapter(child: SizedBox(height: context.h(14))),
      SliverToBoxAdapter(
        child: Obx(
          () => controller.loadFailed.value && controller.months.isNotEmpty
              ? Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.pagePadding,
                  ).copyWith(bottom: context.h(12)),
                  child: RefreshError(onRetry: controller.load),
                )
              : const SizedBox.shrink(),
        ),
      ),
      Obx(
        () => controller.months.isEmpty
            ? const SliverToBoxAdapter(child: _Nothing())
            : SliverMainAxisGroup(
                slivers: [
                  for (final month in controller.months)
                    GalleryMonthSection(
                      key: ValueKey(month.key),
                      headerKey: _keyOf(month.key),
                      month: month,
                    ),
                ],
              ),
      ),
      SliverToBoxAdapter(child: SizedBox(height: context.h(24))),
    ],
  );
}

/// Loading, could not be loaded, or nothing to show.
class _Nothing extends GetView<GalleryController> {
  const _Nothing();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.w(36),
        vertical: context.h(40),
      ),
      child: Obx(() {
        if (controller.isLoading.value) return const DiaryLoading();
        final failed = controller.loadFailed.value;
        final filtered = controller.isFiltered;
        return Column(
          children: [
            Icon(
              failed ? Icons.cloud_off_rounded : Icons.photo_library_outlined,
              size: context.sp(40),
              color: AppColors.warm,
            ),
            SizedBox(height: context.h(12)),
            Text(
              GalleryStrings.get(
                failed
                    ? 'load_failed'
                    : filtered
                    ? 'nothing_found'
                    : 'empty',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(16),
                height: 1.4,
                color: AppColors.textPrimary,
              ),
            ),
            if (failed || filtered)
              TextButton(
                onPressed: failed ? controller.load : controller.showEverything,
                child: Text(
                  failed
                      ? CommonStrings.get('retry')
                      : GalleryStrings.get('show_all'),
                ),
              ),
          ],
        );
      }),
    );
  }
}
