import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/widgets/image/user_avatar.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../../base_screen/controllers/base_screen_controller.dart';
import '../controllers/favorite_controller.dart';
import '../../../core/constants/strings/favorite_strings.dart';

/// Stateless Favorite tab view displaying saved inspiration cards.
class FavoriteView extends GetView<FavoriteController> {
  const FavoriteView({super.key});

  @override
  Widget build(BuildContext context) {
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
                      FavoriteStrings.get('favorite_title'),
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(23),
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    UserAvatar(size: avatarSize),
                  ],
                ),
              ),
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
                                    fontFamily: 'Georgia',
                                    fontSize: context.sp(14),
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
                                      childAspectRatio: 0.80,
                                    ),
                                itemBuilder: (context, index) {
                                  final item = controller.favorites[index];
                                  return _FavoriteCard(
                                    item: item,
                                    onTap: () =>
                                        controller.openFavoriteDetail(item),
                                    onToggleFavorite: () =>
                                        controller.toggleFavorite(index),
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

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.item,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final FavoriteQuoteItem item;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final inset = context.w(14);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF8),
          borderRadius: BorderRadius.circular(context.w(18)),
          border: Border.all(color: AppColors.cardBorder),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D704A32),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(
                    url: item.backgroundUrl,
                    fallbackAsset: 'assets/favBackground.png',
                  ),
                  if (!item.hasPhoto) ...[
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFFFF8ED),
                            Color(0xF2FFF8ED),
                            Color(0xB3FFF8ED),
                          ],
                          stops: [0, 0.65, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: inset,
                      top: context.w(10),
                      child: RotatedBox(
                        quarterTurns: 2,
                        child: Icon(
                          Icons.format_quote_rounded,
                          color: AppColors.primaryLight,
                          size: context.sp(28),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        inset,
                        context.w(44),
                        inset,
                        context.w(8),
                      ),
                      child: Text(
                        item.previewText,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: context.sp(15),
                          fontStyle: FontStyle.italic,
                          color: AppColors.textPrimary,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Obx(() {
                      final saved = item.isFavorite.value;
                      return IconButton(
                        tooltip: FavoriteStrings.get(
                          saved ? 'favorite_remove' : 'favorite_add',
                        ),
                        onPressed: onToggleFavorite,
                        icon: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.white,
                          child: Icon(
                            saved
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 19,
                            color: saved
                                ? const Color(0xFFBB5159)
                                : AppColors.textSecondary,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.w(8),
                vertical: context.h(10),
              ),
              child: Text(
                item.date,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: context.sp(11.5),
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
