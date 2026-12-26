import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/favorite_strings.dart';
import '../../../core/constants/strings/home_strings.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../base_screen/widgets/tab_header.dart';
import '../controllers/home_controller.dart';
import '../widgets/home_background.dart';
import '../widgets/my_children.dart';
import '../widgets/premium_card.dart';
import '../widgets/week_strip.dart';

/// Stateless Home tab view driven by [HomeController].
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: HomeBackground()),
        // Above the picture, or it would hide what a tap draws.
        Material(type: MaterialType.transparency, child: _page(context)),
      ],
    );
  }

  Widget _page(BuildContext context) {
    return SafeArea(
      bottom: false,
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
                context.h(10),
                context.pagePadding,
                context.h(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Header(),
                  Obx(
                    () =>
                        (controller.userFailed.value ||
                                controller.homeFailed.value) &&
                            !controller.isLoading.value
                        ? Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: RefreshError(
                              onRetry: controller.refreshHome,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  SizedBox(height: context.h(14)),
                  const WeekStrip(),
                  SizedBox(height: context.h(14)),
                  const _TodayCard(),
                  SizedBox(height: context.h(14)),
                  const MyChildren(),
                  const PremiumCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends GetView<HomeController> {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Obx(() {
            final name = controller.userName.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppDate.friendly(controller.today),
                  style: TextStyle(
                    fontSize: context.sp(14.5),
                    fontWeight: FontWeight.w600,
                    color: AppColors.warm,
                  ),
                ),
                SizedBox(height: context.h(2)),
                Text(
                  name.isEmpty
                      ? HomeStrings.get('hello')
                      : HomeStrings.get('hello_name', {'name': name}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppFonts.title,
                    fontSize: context.sp(28),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            );
          }),
        ),
        SizedBox(width: context.w(12)),
        const ProfileAvatar(),
      ],
    );
  }
}

/// Today's inspiration and the one main action of Home: today's page. The rest
/// of the card opens the inspiration.
class _TodayCard extends GetView<HomeController> {
  const _TodayCard();

  /// Fades the picture out behind the text.
  static const _wash = Color(0xFFF6E6D5);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.w(22));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppColors.warmShadow,
      ),
      child: Material(
        color: _wash,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: controller.openDailyInspiration,
          child: Stack(
            children: [
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.centerRight,
                  widthFactor: 0.45,
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_wash, _wash.withValues(alpha: 0)],
                        stops: const [0, 0.3],
                      ),
                    ),
                    child: Image.asset(
                      'assets/home_arch.webp',
                      fit: BoxFit.cover,
                      alignment: const Alignment(1, -0.1),
                    ),
                  ),
                ),
              ),
              Container(
                constraints: BoxConstraints(minHeight: context.h(200)),
                padding: EdgeInsets.fromLTRB(
                  context.w(18),
                  context.h(18),
                  context.w(16),
                  context.h(16),
                ),
                child: Obx(() => _content(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final card = controller.featureCard.value;
    final written = controller.isWritten(AppDate.today());
    final quote = card?.dailyInspiration ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        FractionallySizedBox(
          widthFactor: 0.62,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      card?.title ?? '',
                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.w700,
                        color: AppColors.warm,
                      ),
                    ),
                  ),
                  if (card != null) ...[
                    SizedBox(width: context.w(7)),
                    // Shows that the card opens.
                    CircleAvatar(
                      radius: context.sp(10.5),
                      backgroundColor: AppColors.warm,
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: context.sp(18),
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: context.h(6)),
              Text(
                quote,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppFonts.title,
                  // Long ones a little smaller, so they are not cut off.
                  fontSize: context.sp(quote.length > 50 ? 18 : 20),
                  fontWeight: FontWeight.w700,
                  height: 1.28,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: context.h(16)),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: () => controller.openDay(AppDate.today()),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.warm,
                      minimumSize: Size(0, context.h(46)),
                      textStyle: TextStyle(
                        fontFamily: AppFonts.body,
                        fontSize: context.sp(15.5),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    icon: Icon(Icons.edit_rounded, size: context.sp(18)),
                    label: Text(
                      HomeStrings.get(written ? 'open_today' : 'write_today'),
                    ),
                  ),
                ),
              ),
              SizedBox(width: context.w(10)),
              IconButton(
                tooltip: FavoriteStrings.get(
                  controller.todayFavorite.value
                      ? 'favorite_remove'
                      : 'favorite_add',
                ),
                onPressed: controller.toggleTodayFavorite,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.warmPaper,
                ),
                icon: Icon(
                  controller.todayFavorite.value
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: context.sp(22),
                  color: controller.todayFavorite.value
                      ? AppColors.heart
                      : AppColors.warm,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
