import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/base_strings.dart';
import '../../../core/constants/strings/common_strings.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/screen_size.dart';
import '../../favorite/views/favorite_view.dart';
import '../../home/views/home_view.dart';
import '../../memories/views/memories_view.dart';
import '../../more/views/more_view.dart';
import '../controllers/base_screen_controller.dart';

/// Base shell holding all tab pages and the persistent bottom navigation bar.
class BaseScreenView extends GetView<BaseScreenController> {
  const BaseScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => PopScope(
        // The phone's back button goes to Home first, then closes the app.
        canPop: controller.currentIndex.value == BaseScreenController.homeTab,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.selectTab(BaseScreenController.homeTab);
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: IndexedStack(
            index: controller.currentIndex.value,
            children: const [
              HomeView(),
              FavoriteView(),
              MemoriesView(),
              MoreView(),
            ],
          ),
          bottomNavigationBar: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [_OfflineBar(), _BottomBar()],
          ),
        ),
      ),
    );
  }
}

/// Tells that the pages come from this phone because the server is out of
/// reach.
class _OfflineBar extends GetView<BaseScreenController> {
  const _OfflineBar();

  @override
  Widget build(BuildContext context) {
    final offline = Get.find<ApiServices>().offline;
    return Obx(
      () => AnimatedSize(
        duration: const Duration(milliseconds: 200),
        child: !offline.value
            ? const SizedBox(width: double.infinity)
            : Material(
                color: AppColors.tintStrong,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: context.pagePadding,
                    right: context.w(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.cloud_off_rounded,
                        size: context.sp(18),
                        color: AppColors.primary,
                      ),
                      SizedBox(width: context.w(8)),
                      Expanded(
                        child: Text(
                          BaseStrings.get('offline'),
                          style: TextStyle(
                            fontSize: context.sp(14),
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: controller.reloadAll,
                        child: Text(CommonStrings.get('retry')),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _BottomBar extends GetView<BaseScreenController> {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      // Behind the phone's own bar too, so there is no strip in another color.
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: context.h(68),
          child: Row(
            children: [
              const _NavItem(
                tab: BaseScreenController.homeTab,
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: 'tab_home',
              ),
              const _NavItem(
                tab: BaseScreenController.favoritesTab,
                icon: Icons.favorite_border_rounded,
                selectedIcon: Icons.favorite_rounded,
                label: 'tab_favorite',
              ),
              Expanded(
                child: Center(
                  child: Tooltip(
                    message: BaseStrings.get('write_today'),
                    child: Material(
                      color: AppColors.primary,
                      shape: const CircleBorder(),
                      elevation: 5,
                      shadowColor: AppColors.primaryShadow.withValues(
                        alpha: 0.5,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: controller.openCreateMemory,
                        child: SizedBox.square(
                          dimension: context.w(54),
                          child: Icon(
                            Icons.add,
                            color: Colors.white,
                            size: context.sp(29),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const _NavItem(
                tab: BaseScreenController.memoriesTab,
                icon: Icons.auto_stories_outlined,
                selectedIcon: Icons.auto_stories_rounded,
                label: 'tab_memories',
              ),
              const _NavItem(
                tab: BaseScreenController.profileTab,
                icon: Icons.person_outline_rounded,
                selectedIcon: Icons.person_rounded,
                label: 'tab_profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends GetView<BaseScreenController> {
  const _NavItem({
    required this.tab,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final int tab;
  final IconData icon;
  final IconData selectedIcon;

  /// Key in [BaseStrings].
  final String label;

  @override
  Widget build(BuildContext context) {
    // Every tab is equally wide, so the bar stays still when the bold label of
    // the open tab changes.
    return Expanded(
      child: Obx(() {
        final isSelected = controller.currentIndex.value == tab;
        final color = isSelected ? AppColors.primary : AppColors.textSecondary;
        return Semantics(
          button: true,
          selected: isSelected,
          child: InkWell(
            onTap: () => controller.selectTab(tab),
            borderRadius: BorderRadius.circular(context.w(12)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isSelected ? selectedIcon : icon,
                  color: color,
                  size: context.sp(25),
                ),
                SizedBox(height: context.h(3)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    BaseStrings.get(label),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: context.sp(12.5),
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
