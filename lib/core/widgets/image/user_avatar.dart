import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../features/more/controllers/more_controller.dart';
import '../../constants/app_colors.dart';
import 'app_network_image.dart';

/// The signed-in user's profile photo in a circle (person icon when none).
/// Follows the photo set in Profile, so it updates everywhere at once.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MoreController>();
    return Obx(
      () => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.tintStrong,
          shape: BoxShape.circle,
        ),
        clipBehavior: Clip.antiAlias,
        child: AppNetworkImage(
          url: controller.avatarUrl.value,
          width: size,
          height: size,
          fallbackIcon: Icons.person_rounded,
          isCropped: true,
          placeholderColor: AppColors.tintStrong,
        ),
      ),
    );
  }
}
