import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/base_strings.dart';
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(
        () => IndexedStack(
          index: controller.currentIndex.value,
          children: const [
            HomeView(),
            FavoriteView(),
            MemoriesView(),
            MoreView(),
          ],
        ),
      ),
      bottomNavigationBar: _PersistentBottomNavBar(controller: controller),
    );
  }
}

class _PersistentBottomNavBar extends StatelessWidget {
  const _PersistentBottomNavBar({required this.controller});

  final BaseScreenController controller;

  @override
  Widget build(BuildContext context) {
    final fabSize = context.w(56);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: context.w(12),
            offset: Offset(0, -context.h(3)),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: context.h(68),
          child: Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: BaseStrings.get('tab_home'),
                  isSelected: controller.currentIndex.value == 0,
                  onTap: () => controller.selectTab(0),
                ),
                _NavItem(
                  icon: Icons.favorite_border_rounded,
                  label: BaseStrings.get('tab_favorite'),
                  isSelected: controller.currentIndex.value == 1,
                  onTap: () => controller.selectTab(1),
                ),
                GestureDetector(
                  onTap: controller.openCreateMemory,
                  child: Transform.translate(
                    offset: Offset(0, -context.h(14)),
                    child: Container(
                      width: fabSize,
                      height: fabSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.textPrimary,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.textPrimary.withValues(alpha: 0.3),
                            blurRadius: context.w(10),
                            offset: Offset(0, context.h(4)),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.add,
                        color: Colors.white,
                        size: context.sp(28),
                      ),
                    ),
                  ),
                ),
                _NavItem(
                  icon: Icons.note_alt_outlined,
                  label: BaseStrings.get('tab_memories'),
                  isSelected: controller.currentIndex.value == 2,
                  onTap: () => controller.selectTab(2),
                ),
                _NavItem(
                  icon: Icons.grid_view_rounded,
                  label: BaseStrings.get('tab_more'),
                  isSelected: controller.currentIndex.value == 3,
                  onTap: () => controller.selectTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.w(12)),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.w(10),
          vertical: context.h(6),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: context.sp(22)),
            SizedBox(height: context.h(4)),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: context.sp(11.5),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
