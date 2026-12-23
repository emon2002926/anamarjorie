import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../base_screen/widgets/tab_header.dart';
import '../../memories/widgets/day_card.dart';
import '../controllers/favorite_controller.dart';
import '../../../core/constants/strings/favorite_strings.dart';

/// Stateless Favorite tab view: the days the user hearted, with the same cards
/// as Home and Memories.
class FavoriteView extends GetView<FavoriteController> {
  const FavoriteView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.maxContentWidth),
          child: Column(
            children: [
              TabHeader(title: FavoriteStrings.get('favorite_title')),
              Obx(
                () =>
                    controller.loadFailed.value &&
                        controller.favorites.isNotEmpty
                    ? Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.pagePadding,
                        ),
                        child: RefreshError(onRetry: controller.loadFavorites),
                      )
                    : const SizedBox.shrink(),
              ),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value &&
                      controller.favorites.isEmpty) {
                    return const DiaryLoading();
                  }
                  return PullToRefresh(
                    onRefresh: controller.loadFavorites,
                    child: controller.favorites.isEmpty
                        ? ListView(
                            physics: PullToRefresh.physics,
                            children: [
                              SizedBox(height: context.h(140)),
                              if (controller.loadFailed.value)
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: context.pagePadding,
                                  ),
                                  child: RefreshError(
                                    onRetry: controller.loadFavorites,
                                  ),
                                )
                              else ...[
                                Icon(
                                  Icons.favorite_border_rounded,
                                  size: context.sp(40),
                                  color: AppColors.primary,
                                ),
                                SizedBox(height: context.h(12)),
                                Text(
                                  FavoriteStrings.get('favorite_empty'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: context.sp(16),
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ],
                          )
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              final tabletLayout =
                                  context.isTabletDevice &&
                                  constraints.maxWidth >= 600;
                              final padding = context.w(tabletLayout ? 48 : 20);
                              return GridView.builder(
                                physics: PullToRefresh.physics,
                                padding: EdgeInsets.fromLTRB(
                                  padding,
                                  context.h(4),
                                  padding,
                                  context.h(24),
                                ),
                                itemCount: controller.favorites.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: tabletLayout ? 3 : 2,
                                      mainAxisSpacing: context.h(14),
                                      crossAxisSpacing: context.w(14),
                                      childAspectRatio: DayCard.aspectRatio,
                                    ),
                                itemBuilder: (context, index) {
                                  final item = controller.favorites[index];
                                  return GestureDetector(
                                    onTap: () =>
                                        controller.openFavoriteDetail(item),
                                    child: Obx(
                                      () => DayCard(
                                        date: item.day.date,
                                        note: item.text,
                                        backgroundUrl: item.backgroundUrl,
                                        media: item.entry?.media ?? const [],
                                        isInspiration: item.isInspiration,
                                        isFavorite: item.isFavorite.value,
                                        onFavoriteTap: () =>
                                            controller.toggleFavorite(index),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
