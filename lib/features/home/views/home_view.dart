import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../../memories/widgets/memory_card.dart';
import '../controllers/home_controller.dart';

/// Stateless Home tab view driven by [HomeController].
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = context.isTabletDevice ? 3 : 2;
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.maxContentWidth),
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: controller.refreshHome,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                context.pagePadding,
                context.h(12),
                context.pagePadding,
                context.h(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(userName: controller.userName),
                  SizedBox(height: context.h(16)),
                  Obx(
                    () => _DailyInspirationBanner(
                      quote: controller.todayQuote,
                      backgroundUrl: controller.todayBackground,
                      dateLabel: controller.todayLabel,
                      onTap: controller.openDailyInspiration,
                    ),
                  ),
                  SizedBox(height: context.h(22)),
                  Text(
                    'My Memories',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: context.sp(18),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: context.h(12)),
                  Obx(() {
                    if (controller.memories.isEmpty) {
                      return GestureDetector(
                        onTap: controller.onCreateMemory,
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(context.w(18)),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(context.w(14)),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Text(
                            controller.isLoading.value
                                ? 'Loading your memories…'
                                : 'No memories yet. Tap here to write today\'s page.',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: context.sp(14),
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.memories.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: context.h(14),
                        crossAxisSpacing: context.w(14),
                        childAspectRatio: 0.84,
                      ),
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () => controller.openMemory(index),
                          child: MemoryCard(entry: controller.memories[index]),
                        );
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.userName});

  final RxString userName;

  @override
  Widget build(BuildContext context) {
    final avatarSize = context.w(42);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello,',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: context.sp(13),
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: context.h(2)),
            Obx(
              () => Text(
                userName.value,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: context.sp(22),
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        CircleAvatar(
          radius: avatarSize / 2,
          backgroundColor: AppColors.iconSurface,
          child: ClipOval(
            child: Image.asset(
              'assets/avatar.png',
              width: avatarSize,
              height: avatarSize,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Icon(
                Icons.person_rounded,
                size: context.sp(22),
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DailyInspirationBanner extends StatelessWidget {
  const _DailyInspirationBanner({
    required this.quote,
    required this.backgroundUrl,
    required this.dateLabel,
    required this.onTap,
  });

  final String quote;
  final String backgroundUrl;
  final String dateLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: context.h(160),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.w(16)),
          color: const Color(0xFFEFE6DA),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(
              url: backgroundUrl,
              fallbackAsset: 'assets/dailyBanner.png',
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFFF6EFE6).withValues(alpha: 0.88),
                    const Color(0xFFF6EFE6).withValues(alpha: 0.45),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.w(16),
                context.h(18),
                context.w(16),
                context.h(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Inspiration',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: context.sp(12),
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: context.h(8)),
                  Text(
                    quote,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: context.sp(16.5),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      height: 1.35,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Text(
                        dateLabel,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: context.sp(11.5),
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(width: context.w(20)),
                      Container(
                        width: context.w(16),
                        height: context.h(4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      SizedBox(width: context.w(4)),
                      Container(
                        width: context.w(6),
                        height: context.h(4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      SizedBox(width: context.w(4)),
                      Container(
                        width: context.w(6),
                        height: context.h(4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
