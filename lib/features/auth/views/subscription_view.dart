import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/auth_strings.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../routes/app_routes.dart';
import '../models/plan_model.dart';
import '../widgets/auth_scaffold.dart';

class SubscriptionView extends StatelessWidget {
  const SubscriptionView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: AuthStrings.get('subscription_title'),
      subtitle: AuthStrings.get('subscription_subtitle'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final plan in PlanModel.catalog)
            Padding(
              padding: EdgeInsets.only(bottom: context.h(16)),
              child: _PlanCard(plan: plan),
            ),
          SizedBox(height: context.h(6)),
          AppPrimaryButton(
            label: AuthStrings.get('subscription_continue'),
            onPressed: () => Get.offAllNamed(AppRoutes.home),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan});

  final PlanModel plan;

  @override
  Widget build(BuildContext context) {
    final (icon, iconColor) = switch (plan.id) {
      'Monthly' => (Icons.emoji_events_rounded, const Color(0xFFE0A822)),
      'Yearly' => (Icons.workspace_premium_rounded, const Color(0xFFE5B82E)),
      _ => (Icons.star_rounded, const Color(0xFFE0B422)),
    };
    final radius = context.w(14);
    final iconBox = context.w(44);
    final checkSize = context.w(16);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          child: Container(
            padding: EdgeInsets.all(context.w(16)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: AppColors.cardBorder),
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
                  child: Icon(icon, color: iconColor, size: context.sp(22)),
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
                              plan.localizedName,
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
                                plan.priceWithInterval,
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
                      for (final feature in plan.localizedFeatures)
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
        if (plan.id == 'Yearly')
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
                AuthStrings.get('subscription_best_value'),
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
