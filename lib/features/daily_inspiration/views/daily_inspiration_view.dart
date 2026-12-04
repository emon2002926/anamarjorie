import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/screen_size.dart';
import '../../../core/theme/app_colors.dart';
import '../controllers/daily_inspiration_controller.dart';

/// Full-screen Daily Inspiration view using assets/Daily1.png, Daily2.png, or favBackground.png.
class DailyInspirationView extends GetView<DailyInspirationController> {
  const DailyInspirationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: controller.pageController,
            onPageChanged: controller.onPageChanged,
            itemCount: controller.items.length,
            itemBuilder: (context, index) {
              final item = controller.items[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    item.backgroundAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFF3E9DC),
                            Color(0xFFE7D8C5),
                          ],
                        ),
                      ),
                    ),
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
                                    color: Colors.white.withValues(alpha: 0.65),
                                    blurRadius: context.w(12),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: context.h(18)),
                            Obx(
                              () => _HeartBubbleButton(
                                isLiked: item.isLiked.value,
                                onTap: () => controller.toggleLike(index),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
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
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _SkipPillButton(
                          label: controller.closeLabel,
                          onPressed: controller.skip,
                        ),
                      ),
                      SizedBox(width: context.w(14)),
                      Expanded(
                        flex: 3,
                        child: _MoreInspirationButton(
                          onPressed: controller.moreInspiration,
                        ),
                      ),
                    ],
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
  const _HeartBubbleButton({
    required this.isLiked,
    required this.onTap,
  });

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
  const _SkipPillButton({
    required this.label,
    required this.onPressed,
  });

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

class _MoreInspirationButton extends StatelessWidget {
  const _MoreInspirationButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = context.w(32);
    return SizedBox(
      height: context.h(52),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryLight,
              AppColors.primaryDark,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8B684E).withValues(alpha: 0.25),
              blurRadius: context.w(12),
              offset: Offset(0, context.h(4)),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(radius),
            child: Center(
              child: Text(
                'MORE INSPIRATION',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.sp(12.5),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
