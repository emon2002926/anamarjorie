import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/more_strings.dart';
import '../../../core/util/screen_size.dart';
import '../controllers/more_controller.dart';
import 'warm_panel.dart';

/// How much of the plan's storage is used and free. Nearly full it turns red and
/// offers the bigger plan.
class StorageCard extends GetView<MoreController> {
  const StorageCard({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final space = controller.storage;
    if (space == null) return const SizedBox.shrink();
    final bigger = controller.planWithMoreStorage;
    final isNearlyFull = space.mark > 0;
    final color = space.mark >= 95
        ? AppColors.error
        : isNearlyFull
        ? AppColors.warningDark
        : AppColors.warm;
    final quiet = TextStyle(
      fontSize: context.sp(14),
      color: AppColors.warmMuted,
    );
    return Padding(
      padding: EdgeInsets.only(top: context.h(14)),
      child: WarmPanel(
        child: Padding(
          padding: EdgeInsets.all(context.w(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: context.w(12),
                children: [
                  Text(
                    MoreStrings.get('storage_title'),
                    style: TextStyle(
                      fontSize: context.sp(15.5),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    MoreStrings.get('storage_left', {
                      'left': controller.sizeLabel(space.left),
                    }),
                    style: quiet.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isNearlyFull ? color : AppColors.warmMuted,
                    ),
                  ),
                ],
              ),
              SizedBox(height: context.h(9)),
              ClipRRect(
                borderRadius: BorderRadius.circular(context.w(5)),
                child: LinearProgressIndicator(
                  value: space.share,
                  minHeight: context.h(9),
                  color: color,
                  backgroundColor: AppColors.warmTintStrong,
                ),
              ),
              SizedBox(height: context.h(8)),
              Text(
                space.isFull
                    ? MoreStrings.get('storage_full')
                    : MoreStrings.get('storage_used', {
                        'used': controller.sizeLabel(space.used),
                        'total': controller.sizeLabel(space.total),
                      }),
                style: quiet,
              ),
              if (isNearlyFull && bigger != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => controller.openSubscription(plan: bigger),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size(0, context.h(38)),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(MoreStrings.get('sub_see_plans')),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  });
}
