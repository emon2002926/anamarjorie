import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/base_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/background/app_background.dart';
import '../../favorite/views/favorite_view.dart';
import '../../gallery/controllers/gallery_controller.dart';
import '../../gallery/views/gallery_view.dart';
import '../../home/views/home_view.dart';
import '../../more/views/more_view.dart';
import '../controllers/base_screen_controller.dart';
import '../widgets/offline_bar.dart';

/// Base shell holding all tab pages and the persistent bottom navigation bar.
class BaseScreenView extends GetView<BaseScreenController> {
  const BaseScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => PopScope(
        // The phone's back button closes the Gallery's search, then goes to
        // Home, then closes the app.
        canPop: controller.currentIndex.value == BaseScreenController.homeTab,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (controller.currentIndex.value ==
                  BaseScreenController.galleryTab &&
              Get.find<GalleryController>().closeSearchOnBack()) {
            return;
          }
          controller.selectTab(BaseScreenController.homeTab);
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: AppBackground(
            child: IndexedStack(
              index: controller.currentIndex.value,
              children: const [
                HomeView(),
                FavoriteView(),
                GalleryView(),
                MoreView(),
              ],
            ),
          ),
          bottomNavigationBar: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [OfflineBar(), _BottomBar()],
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
        color: AppColors.warmBar,
        border: Border(top: BorderSide(color: AppColors.warmBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: context.h(68),
          child: const Row(
            children: [
              _NavItem(
                tab: BaseScreenController.homeTab,
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: 'tab_home',
              ),
              _NavItem(
                tab: BaseScreenController.favoritesTab,
                icon: Icons.favorite_border_rounded,
                selectedIcon: Icons.favorite_rounded,
                label: 'tab_favorite',
              ),
              _NavItem(
                tab: BaseScreenController.galleryTab,
                icon: Icons.photo_library_outlined,
                selectedIcon: Icons.photo_library_rounded,
                label: 'tab_gallery',
              ),
              _NavItem(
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
        final color = isSelected ? AppColors.warm : AppColors.warmMuted;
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
