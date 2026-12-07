import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_scaffold.dart';

/// Stateless subscription plan selection screen driven by [AuthController].
class SubscriptionView extends GetView<AuthController> {
  const SubscriptionView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Upgrade to access premium\nfeatures',
      subtitle:
          "Unlock exclusive tools and personalized experiences designed\nto support your child's growth and make parenting easier.",
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < controller.plans.length; i++) ...[
              Obx(() {
                final plan = controller.plans[i];
                final isSelected = controller.selectedPlanId.value == plan.id;
                return _PlanCard(
                  plan: plan,
                  isSelected: isSelected,
                  onTap: () => controller.selectPlan(plan.id),
                );
              }),
              if (i < controller.plans.length - 1)
                SizedBox(height: context.h(16)),
            ],
            SizedBox(height: context.h(22)),
            AppPrimaryButton(
              label: 'CONTINUE',
              onPressed: controller.continueWithPlan,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.isSelected,
    required this.onTap,
  });

  final SubscriptionPlan plan;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = context.w(14);
    final iconBox = context.w(44);
    final checkSize = context.w(16);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(radius),
            child: Container(
              padding: EdgeInsets.all(context.w(16)),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.cardBorder,
                  width: isSelected ? 1.8 : 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: iconBox,
                    height: iconBox,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.background,
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Icon(
                      plan.icon,
                      color: plan.iconColor,
                      size: context.sp(22),
                    ),
                  ),
                  SizedBox(width: context.w(14)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                plan.title,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: context.sp(16),
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            SizedBox(width: context.w(8)),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  plan.price,
                                  style: TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: context.sp(15),
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: context.h(10)),
                        for (final feature in plan.features)
                          Padding(
                            padding: EdgeInsets.only(bottom: context.h(6)),
                            child: Row(
                              children: [
                                Container(
                                  width: checkSize,
                                  height: checkSize,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check,
                                    size: context.sp(11),
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: context.w(8)),
                                Expanded(
                                  child: Text(
                                    feature,
                                    style: TextStyle(
                                      fontFamily: 'Georgia',
                                      fontSize: context.sp(13),
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (plan.badgeText != null)
          Positioned(
            top: -context.h(10),
            right: context.w(16),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.w(12),
                vertical: context.h(3),
              ),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(context.w(12)),
              ),
              child: Text(
                plan.badgeText!,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: context.sp(11),
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
