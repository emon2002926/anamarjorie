import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../../../core/constants/strings/daily_inspiration_strings.dart';
import '../../../core/constants/strings/favorite_strings.dart';
import '../controllers/daily_inspiration_controller.dart';

/// Full-screen Daily Inspiration pages: the day's background with its quote.
class DailyInspirationView extends GetView<DailyInspirationController> {
  const DailyInspirationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Obx(() {
            if (controller.items.isEmpty) {
              return Container(
                color: const Color(0xFFF3E9DC),
                child: PullToRefresh.centered(
                  onRefresh: controller.refreshItems,
                  child: controller.isLoading.value
                      ? const DiaryLoading()
                      : Text(
                          DailyInspirationStrings.get('empty'),
                          style: TextStyle(
                            fontSize: context.sp(15),
                            color: AppColors.textSecondary,
                          ),
                        ),
                ),
              );
            }
            return PageView.builder(
              controller: controller.pageController,
              onPageChanged: controller.onPageChanged,
              itemCount: controller.items.length,
              itemBuilder: (context, index) {
                final item = controller.items[index];
                // Each page is a full-height scrollable so a vertical pull
                // refreshes; horizontal swipes still change the page.
                return LayoutBuilder(
                  builder: (context, constraints) => PullToRefresh(
                    onRefresh: controller.refreshItems,
                    child: SingleChildScrollView(
                      physics: PullToRefresh.physics,
                      child: SizedBox(
                        width: constraints.maxWidth,
                        height: constraints.maxHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AppNetworkImage(
                              url: item.backgroundUrl,
                              placeholderColor: AppColors.creamDark,
                            ),
                            Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: context.maxContentWidth,
                                ),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: context.w(32),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item.quote,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: AppFonts.title,
                                          fontSize: context.sp(26),
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                          height: 1.35,
                                          shadows: [
                                            Shadow(
                                              color: Colors.white.withValues(
                                                alpha: 0.65,
                                              ),
                                              blurRadius: context.w(12),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: context.h(18)),
                                      Obx(
                                        () => _HeartBubbleButton(
                                          isLiked: item.isLiked.value,
                                          onTap: () =>
                                              controller.toggleLike(index),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.maxContentWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.w(24),
                    0,
                    context.w(24),
                    context.h(24),
                  ),
                  child: Center(
                    // At the bottom, not in the middle of the quote.
                    heightFactor: 1,
                    child: SizedBox(
                      width: context.w(180),
                      child: _SkipPillButton(
                        label: controller.closeText,
                        onPressed: controller.skip,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeartBubbleButton extends StatelessWidget {
  const _HeartBubbleButton({required this.isLiked, required this.onTap});

  final bool isLiked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: FavoriteStrings.get(
        isLiked ? 'favorite_remove' : 'favorite_add',
      ),
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.paper.withValues(alpha: 0.92),
        padding: EdgeInsets.all(context.w(12)),
      ),
      icon: Icon(
        isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        size: context.sp(24),
        color: isLiked ? AppColors.heart : AppColors.primary,
      ),
    );
  }
}

class _SkipPillButton extends StatelessWidget {
  const _SkipPillButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = context.w(32);
    return SizedBox(
      height: context.h(52),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: Colors.white.withValues(alpha: 0.72),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.9),
            width: 1.5,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(radius),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: context.sp(16.5),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
