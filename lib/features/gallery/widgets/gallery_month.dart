import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/common_strings.dart';
import '../../../core/constants/strings/gallery_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../controllers/gallery_controller.dart';
import '../models/gallery_model.dart';
import 'gallery_tile.dart';
import 'gallery_viewer.dart';

/// "60 items"
String itemCount(int count) => GalleryStrings.get(
  count == 1 ? 'items_one' : 'items_many',
  {'n': '$count'},
);

/// A month: its name, which stays in view while its files pass under it and
/// opens and closes it, and the files in rows of three.
class GalleryMonthSection extends GetView<GalleryController> {
  const GalleryMonthSection({super.key, required this.month, this.headerKey});

  final GalleryMonth month;

  /// To scroll to it.
  final Key? headerKey;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isOpen = controller.openMonths.contains(month.key);
      final items = controller.itemsOf(month.key);
      return SliverMainAxisGroup(
        slivers: [
          SliverPersistentHeader(
            pinned: isOpen,
            delegate: _HeaderDelegate(
              height:
                  context.h(26) +
                  MediaQuery.textScalerOf(context).scale(context.sp(20)) * 1.3,
              child: _header(context, isOpen),
            ),
          ),
          if (isOpen && items != null) _files(context, items),
          if (isOpen && items == null)
            SliverToBoxAdapter(child: _waiting(context)),
        ],
      );
    });
  }

  Widget _header(BuildContext context, bool isOpen) => Semantics(
    key: headerKey,
    button: true,
    expanded: isOpen,
    label: GalleryStrings.get(isOpen ? 'month_close' : 'month_open', {
      'month': '${month.title}, ${itemCount(month.count)}',
    }),
    excludeSemantics: true,
    child: InkWell(
      onTap: () => controller.toggleMonth(month.key),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.warmBorder)),
          ),
          child: Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    month.title,
                    style: TextStyle(
                      fontFamily: AppFonts.title,
                      fontSize: context.sp(20),
                      fontWeight: FontWeight.w700,
                      color: AppColors.warm,
                    ),
                  ),
                ),
              ),
              SizedBox(width: context.w(8)),
              Text(
                itemCount(month.count),
                style: TextStyle(
                  fontSize: context.sp(14.5),
                  color: AppColors.textSecondary,
                ),
              ),
              Icon(
                isOpen
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: context.sp(24),
                color: AppColors.warm,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _files(BuildContext context, GalleryItems items) {
    final gap = context.w(5);
    final failed = controller.failedMore.contains(month.key);
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        context.pagePadding / 2,
        context.h(2),
        context.pagePadding / 2,
        context.h(16),
      ),
      sliver: SliverGrid.builder(
        itemCount: items.list.length + (items.hasMore ? 1 : 0),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: context.isTabletDevice ? 4 : 3,
          mainAxisSpacing: gap,
          crossAxisSpacing: gap,
        ),
        itemBuilder: (context, index) {
          if (index == items.list.length) {
            if (failed) return _moreFailed(context);
            // Built shortly before it comes into view.
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => controller.loadMore(month.key),
            );
            return const Center(
              child: CircularProgressIndicator(color: AppColors.warm),
            );
          }
          final item = items.list[index];
          return GalleryTile(
            key: ValueKey(item.media.id),
            item: item,
            onTap: () => showGalleryItem(context, controller, items.list, item),
          );
        },
      ),
    );
  }

  /// In the place of the next file: a spinner would turn for ever.
  Widget _moreFailed(BuildContext context) => Material(
    color: AppColors.warmTintStrong,
    borderRadius: BorderRadius.circular(context.w(12)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => controller.loadMore(month.key),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(context.w(6)),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.refresh_rounded,
                  size: context.sp(28),
                  color: AppColors.warm,
                ),
                Text(
                  CommonStrings.get('retry'),
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w700,
                    color: AppColors.warm,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _waiting(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: context.pagePadding,
      vertical: context.h(20),
    ),
    child: controller.failedMonths.contains(month.key)
        ? RefreshError(onRetry: () async => controller.retryMonth(month.key))
        : const Center(child: CircularProgressIndicator(color: AppColors.warm)),
  );
}

/// As high as one line, on paper of its own once the files pass under it.
class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  const _HeaderDelegate({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      Material(
        color: shrinkOffset > 0 ? AppColors.warmBar : Colors.transparent,
        elevation: shrinkOffset > 0 ? 2 : 0,
        shadowColor: AppColors.primaryShadow.withValues(alpha: 0.3),
        child: SizedBox.expand(child: child),
      );

  @override
  bool shouldRebuild(_HeaderDelegate old) =>
      old.height != height || old.child != child;
}
