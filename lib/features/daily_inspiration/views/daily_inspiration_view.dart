import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/daily_inspiration_strings.dart';
import '../../../core/themes/themes.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_round_button.dart';
import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../controllers/daily_inspiration_controller.dart';
import '../models/photo_mood.dart';
import '../widgets/day_photo.dart';
import '../widgets/day_prints.dart';
import '../widgets/day_words.dart';
import '../widgets/falling_petals.dart';

/// Full-screen Daily Inspiration: the photo of the day with its quote. The days
/// before are one swipe, or a tap on a small print, away.
class DailyInspirationView extends GetView<DailyInspirationController> {
  const DailyInspirationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Obx(
            () => controller.items.isEmpty ? const _NoPages() : const _Pages(),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.fromLTRB(context.w(16), context.h(8), 0, 0),
                child: const AppBackButton(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoPages extends GetView<DailyInspirationController> {
  const _NoPages();

  @override
  Widget build(BuildContext context) => PullToRefresh.centered(
    onRefresh: controller.refreshItems,
    child: Obx(() {
      if (controller.isLoading.value) return const DiaryLoading();
      if (controller.loadFailed.value) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
          child: RefreshError(
            message: DailyInspirationStrings.get('load_failed'),
            onRetry: controller.refreshItems,
          ),
        );
      }
      return Text(
        DailyInspirationStrings.get('empty'),
        style: TextStyle(
          fontSize: context.sp(15),
          color: AppColors.textSecondary,
        ),
      );
    }),
  );
}

/// The photo lies still behind the pages: only the words are swiped away.
class _Pages extends GetView<DailyInspirationController> {
  const _Pages();

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Obx(() {
      final items = controller.items.toList();
      final index = controller.currentIndex.value;
      final isLoading = controller.isLoading.value;
      return TweenAnimationBuilder(
        tween: PhotoMoodTween(end: controller.mood.value),
        duration: const Duration(milliseconds: 900),
        builder: (context, mood, _) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: _phoneBars(mood),
          child: Stack(
            fit: StackFit.expand,
            children: [
              DayPhoto(
                item: items[index],
                neighbours: [
                  if (index + 1 < items.length) items[index + 1],
                  if (index > 0) items[index - 1],
                ],
                isLoading: isLoading,
                onMood: (mood) => controller.mood.value = mood,
              ),
              _Shade(mood.shade),
              if (!MediaQuery.disableAnimationsOf(context))
                FallingPetals(colors: mood.petals),
              Padding(
                // The words never get under the prints.
                padding: EdgeInsets.only(
                  bottom: padding.bottom + context.h(16) + context.w(100),
                ),
                child: PageView.builder(
                  controller: controller.pageController,
                  onPageChanged: controller.onPageChanged,
                  itemCount: items.length,
                  itemBuilder: (context, i) => PullToRefresh(
                    onRefresh: controller.refreshItems,
                    child: SingleChildScrollView(
                      physics: PullToRefresh.physics,
                      // Under the back button.
                      padding: EdgeInsets.only(
                        top: padding.top + context.h(8) + context.w(58),
                        bottom: context.h(12),
                      ),
                      child: Center(
                        child: _FadingAway(
                          index: i,
                          child: DayWords(
                            key: ValueKey(items[i].date),
                            item: items[i],
                            mood: mood,
                            arrives: i == index,
                            onLove: () => controller.toggleLike(i),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (items.length > 1)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: padding.bottom + context.h(16),
                  child: _RisingUp(
                    child: DayPrints(
                      items: items,
                      selected: index,
                      onTap: controller.showDay,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }

  /// The clock and the phone's own buttons stay readable on a dark photo.
  static SystemUiOverlayStyle _phoneBars(PhotoMood mood) {
    Brightness on({required bool dark}) =>
        dark ? Brightness.light : Brightness.dark;
    return appSystemBars.copyWith(
      statusBarIconBrightness: on(dark: mood.isTopDark),
      // iOS asks for the brightness of what is behind the clock.
      statusBarBrightness: on(dark: !mood.isTopDark),
      systemNavigationBarIconBrightness: on(dark: mood.isBottomDark),
    );
  }
}

/// Softens the photo behind the words, as much as it needs, and leaves the lower
/// part as it is.
class _Shade extends StatelessWidget {
  const _Shade(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => color.a == 0
      ? const SizedBox.shrink()
      : DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.14, 0.56, 0.84],
              colors: [
                color.withValues(alpha: color.a * 0.8),
                color,
                color,
                color.withValues(alpha: 0),
              ],
            ),
          ),
        );
}

/// While swiping, the words of a day fade away and stay a little behind the
/// finger.
class _FadingAway extends GetView<DailyInspirationController> {
  const _FadingAway({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pages = controller.pageController;
    return AnimatedBuilder(
      animation: pages,
      child: child,
      builder: (context, child) {
        final away = pages.hasClients && pages.position.haveDimensions
            ? pages.page! - index
            : 0.0;
        return Opacity(
          opacity: (1 - away.abs() * 1.6).clamp(0, 1),
          child: Transform.translate(
            offset: Offset(away * context.screenWidth * 0.35, 0),
            child: child,
          ),
        );
      },
    );
  }
}

/// Comes up from below, once.
class _RisingUp extends StatelessWidget {
  const _RisingUp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: 1.0, end: 0.0),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 800),
    curve: Curves.easeOutCubic,
    child: child,
    builder: (context, down, child) => Opacity(
      opacity: 1 - down,
      child: Transform.translate(
        offset: Offset(0, down * context.h(70)),
        child: child,
      ),
    ),
  );
}
