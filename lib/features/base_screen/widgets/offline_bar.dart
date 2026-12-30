import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/base_strings.dart';
import '../../../core/constants/strings/common_strings.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/screen_size.dart';
import '../controllers/base_screen_controller.dart';

/// Tells that the pages come from this phone because the server is out of
/// reach.
class OfflineBar extends GetView<BaseScreenController> {
  const OfflineBar({super.key});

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
