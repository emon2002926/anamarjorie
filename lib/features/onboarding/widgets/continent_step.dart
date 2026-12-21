import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../../../core/constants/strings/onboarding_strings.dart';
import '../controllers/onboarding_controller.dart';
import '../models/region_model.dart';
import 'onboarding_step_scaffold.dart';

/// Second onboarding step for choosing the user's continent.
class ContinentStep extends GetView<OnboardingController> {
  const ContinentStep({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingStepScaffold(
      title: OnboardingStrings.get('continent_title'),
      subtitle: OnboardingStrings.get('continent_subtitle'),
      buttonLabel: OnboardingStrings.get('continent_continue'),
      onButtonPressed: controller.nextPage,
      body: Obx(() {
        if (controller.continents.isEmpty) {
          if (controller.isLoadingRegions.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          return _RegionsError(onRetry: controller.loadRegions);
        }
        return ListView.separated(
          padding: EdgeInsets.zero,
          itemCount: controller.continents.length,
          separatorBuilder: (_, _) => SizedBox(height: context.h(14)),
          itemBuilder: (context, index) {
            final option = controller.continents[index];
            return Obx(() {
              final isSelected =
                  controller.selectedContinent.value == option.name;
              return _ContinentCard(
                option: option,
                isSelected: isSelected,
                onTap: () => controller.selectContinent(option.name),
              );
            });
          },
        );
      }),
    );
  }
}

class _ContinentCard extends StatelessWidget {
  const _ContinentCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final RegionModel option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = context.w(8);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.w(14),
            vertical: context.h(12),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.cardBorder,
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
                  borderRadius: BorderRadius.circular(context.w(6)),
                ),
                clipBehavior: Clip.antiAlias,
                child: AppNetworkImage(
                  url: option.imageUrl,
                  fallbackAsset: option.fallbackAsset,
                ),
              ),
              SizedBox(width: context.w(14)),
              Expanded(
                child: Text(
                  option.name,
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
  }
}

class _RegionsError extends StatelessWidget {
  const _RegionsError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            OnboardingStrings.get('continent_error'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: context.sp(14),
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: context.h(12)),
          TextButton(
            onPressed: onRetry,
            child: Text(
              OnboardingStrings.get('continent_retry'),
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: context.sp(14),
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
