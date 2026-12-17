import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/widgets/image/user_avatar.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../../base_screen/controllers/base_screen_controller.dart';
import '../controllers/favorite_controller.dart';

/// Stateless Favorite tab view displaying saved inspiration cards.
class FavoriteView extends GetView<FavoriteController> {
  const FavoriteView({super.key});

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
                      'Favorite',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(20),
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    UserAvatar(size: avatarSize),
                  ],
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value &&
                      controller.favorites.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: controller.loadFavorites,
                    child: controller.favorites.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: context.h(140)),
                              Icon(
                                Icons.favorite_border_rounded,
                                size: context.sp(40),
                                color: AppColors.primary,
                              ),
                              SizedBox(height: context.h(12)),
                              Text(
                                controller.loadFailed.value
                                    ? 'Could not load favorites. Pull to retry.'
                                    : 'Tap the heart on a memory\nto keep it here.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: context.sp(14),
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          )
                        : GridView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              context.pagePadding,
                              context.h(4),
                              context.pagePadding,
                              context.h(24),
                            ),
                            itemCount: controller.favorites.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  mainAxisSpacing: context.h(14),
                                  crossAxisSpacing: context.w(14),
                                  childAspectRatio: 0.84,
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
    final radius = context.w(12);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: const Color(0xFFF3E9DC),
          border: Border.all(color: AppColors.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(
              url: item.backgroundUrl,
              fallbackAsset: 'assets/favBackground.png',
            ),
            if (!item.hasPhoto)
              Container(color: const Color(0xFFF7F0E6).withValues(alpha: 0.72)),
            Padding(
              padding: EdgeInsets.all(context.w(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!item.hasPhoto)
                    Expanded(
                      child: Text(
                        item.previewText,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: context.sp(13),
                          fontStyle: FontStyle.italic,
                          color: AppColors.textPrimary,
                          height: 1.35,
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.w(8),
                      vertical: context.h(3),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(context.w(10)),
                    ),
                    child: Text(
                      item.date,
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(10.5),
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: context.w(8),
              right: context.w(8),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onToggleFavorite,
                child: Container(
                  padding: EdgeInsets.all(context.w(6)),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    shape: BoxShape.circle,
                  ),
                  child: Obx(
                    () => Icon(
                      item.isFavorite.value
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: context.sp(18),
                      color: item.isFavorite.value
                          ? AppColors.error
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
