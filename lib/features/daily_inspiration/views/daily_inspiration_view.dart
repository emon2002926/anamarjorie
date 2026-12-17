import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../core/widgets/image/app_network_image.dart';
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
                      ? const CircularProgressIndicator(
                          color: AppColors.primary,
                        )
                      : Text(
                          'No inspiration to show yet.',
                          style: TextStyle(
                            fontFamily: 'Georgia',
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
                              fallbackAsset: 'assets/Daily1.png',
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
                                          fontFamily: 'Georgia',
                                          fontSize: context.sp(24),
                                          fontWeight: FontWeight.w600,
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
                    child: SizedBox(
                      width: context.w(180),
                      child: _SkipPillButton(
                        label: controller.closeLabel,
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: context.w(44),
        height: context.h(36),
        decoration: BoxDecoration(
          color: isLiked
              ? const Color(0xFFE84A5F)
              : Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(context.w(10)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: context.w(8),
              offset: Offset(0, context.h(3)),
            ),
          ],
        ),
        child: Icon(
          isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: context.sp(20),
          color: isLiked ? Colors.white : const Color(0xFFE84A5F),
        ),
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
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.3,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
