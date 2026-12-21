import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/widgets/image/user_avatar.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../../../core/constants/strings/home_strings.dart';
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
          child: PullToRefresh(
            onRefresh: controller.refreshHome,
            child: SingleChildScrollView(
              physics: PullToRefresh.physics,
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
                  Obx(
                    () =>
                        (controller.loadFailed.value ||
                                controller.recentFailed.value) &&
                            !controller.isLoading.value
                        ? Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: RefreshError(
                              onRetry: controller.refreshHome,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  SizedBox(height: context.h(16)),
                  Obx(
                    () => _DailyInspirationBanner(
                      quote: controller.todayQuote,
                      backgroundUrl: controller.todayBanner,
                      dateLabel: controller.todayLabel,
                      onTap: controller.openDailyInspiration,
                    ),
                  ),
                  SizedBox(height: context.h(22)),
                  Text(
                    HomeStrings.get('my_memories'),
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
                      if (controller.isLoading.value) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: DiaryLoading(),
                        );
                      }
                      if (controller.recentFailed.value) {
                        return const SizedBox.shrink();
                      }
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
                            HomeStrings.get('no_memories'),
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                HomeStrings.get('hello'),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
        ),
        UserAvatar(size: avatarSize),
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
                    HomeStrings.get('daily_inspiration'),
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
