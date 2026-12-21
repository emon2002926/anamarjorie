import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../controllers/more_controller.dart';
import '../widgets/more_subpage_scaffold.dart';
import '../../../core/constants/strings/more_strings.dart';
import '../../../core/constants/strings/common_strings.dart';

/// Stateless Select Region screen driven by [MoreController].
class SelectContinentalView extends GetView<MoreController> {
  const SelectContinentalView({super.key});

  @override
  Widget build(BuildContext context) {
    final radius = context.w(8);
    return MoreSubpageScaffold(
      title: MoreStrings.get('region_title'),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          context.pagePadding,
          context.h(12),
          context.pagePadding,
          context.h(28),
        ),
        child: Obx(() {
          Future<void> refresh() => controller.loadRegions(force: true);
          if (controller.isLoadingRegions.value &&
              controller.continents.isEmpty) {
            return PullToRefresh.centered(
              onRefresh: refresh,
              child: const DiaryLoading(),
            );
          }
          if (controller.continents.isEmpty) {
            return PullToRefresh.centered(
              onRefresh: refresh,
              child: TextButton(
                onPressed: controller.loadRegions,
                child: Text(MoreStrings.get('region_load_failed')),
              ),
            );
          }
          return PullToRefresh(
            onRefresh: refresh,
            child: SingleChildScrollView(
              physics: PullToRefresh.physics,
              child: Column(
                children: [
                  for (final continent in controller.continents)
                    Padding(
                      padding: EdgeInsets.only(bottom: context.h(14)),
                      child: Obx(() {
                        final isSelected =
                            controller.selectedContinent.value ==
                            continent.name;
                        return Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(radius),
                          child: InkWell(
                            onTap: () =>
                                controller.selectContinent(continent.name),
                            borderRadius: BorderRadius.circular(radius),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.w(14),
                                vertical: context.h(12),
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(radius),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.cardBorder,
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: context.w(36),
                                    height: context.w(36),
                                    decoration: BoxDecoration(
                                      color: AppColors.iconSurface,
                                      borderRadius: BorderRadius.circular(
                                        context.w(6),
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: AppNetworkImage(
                                      url: continent.imageUrl,
                                      fallbackAsset: continent.fallbackAsset,
                                    ),
                                  ),
                                  SizedBox(width: context.w(14)),
                                  Expanded(
                                    child: Text(
                                      continent.name,
                                      style: TextStyle(
                                        fontFamily: 'Georgia',
                                        fontSize: context.sp(15),
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Container(
                                      width: context.w(22),
                                      height: context.w(22),
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.check,
                                        size: context.sp(14),
                                        color: Colors.white,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  SizedBox(height: context.h(16)),
                  AppPrimaryButton(
                    label: controller.isSaving.value
                        ? MoreStrings.get('more_saving')
                        : CommonStrings.get('save').toUpperCase(),
                    onPressed: controller.saveContinent,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
