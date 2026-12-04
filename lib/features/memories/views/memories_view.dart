import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/screen_size.dart';
import '../../../core/theme/app_colors.dart';
import '../../base_screen/controllers/base_screen_controller.dart';
import '../controllers/memories_controller.dart';

/// Stateless Memories tab view matching the Memories design.
class MemoriesView extends GetView<MemoriesController> {
  const MemoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = context.isTabletDevice ? 3 : 2;
    final avatarSize = context.w(40);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.maxContentWidth),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  context.w(12),
                  context.h(8),
                  context.pagePadding,
                  context.h(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        if (Get.isRegistered<BaseScreenController>()) {
                          Get.find<BaseScreenController>().selectTab(0);
                        } else {
                          Get.back();
                        }
                      },
                      icon: Icon(
                        Icons.chevron_left_rounded,
                        size: context.sp(28),
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Memories',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(20),
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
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
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.fromLTRB(
                    context.pagePadding,
                    context.h(4),
                    context.pagePadding,
                    context.h(24),
                  ),
                  itemCount: controller.memories.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: context.h(14),
                    crossAxisSpacing: context.w(14),
                    childAspectRatio: 0.84,
                  ),
                  itemBuilder: (context, index) {
                    final entry = controller.memories[index];
                    return GestureDetector(
                      onTap: () => controller.openMemoryDetail(entry: entry),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(context.w(14)),
                          color: const Color(0xFFEBE2D5),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          entry.imageAsset,
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
