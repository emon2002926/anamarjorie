import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/more_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../routes/app_routes.dart';
import '../../auth/models/plan_model.dart';
import '../controllers/more_controller.dart';
import '../widgets/more_subpage_scaffold.dart';

/// Subscription page: the plan the user has, and the ones to choose from.
class SubscriptionPricingView extends GetView<MoreController> {
  const SubscriptionPricingView({super.key});

  @override
  Widget build(BuildContext context) {
    return MoreSubpageScaffold(
      title: MoreStrings.get('sub_title'),
      bottom: const _SwitchBar(),
      body: PullToRefresh(
        onRefresh: () =>
            Future.wait([controller.loadProfile(), controller.loadPlans()]),
        child: SingleChildScrollView(
          physics: PullToRefresh.physics,
          padding: EdgeInsets.symmetric(
            horizontal: context.pagePadding,
            vertical: context.h(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _CurrentPlanCard(),
              SizedBox(height: context.h(22)),
              Text(
                MoreStrings.get('sub_plans'),
                style: TextStyle(
                  fontFamily: AppFonts.title,
                  fontSize: context.sp(19),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: context.h(12)),
              Obx(
                () => Column(
                  children: [
                    for (final plan in controller.plans)
                      Padding(
                        padding: EdgeInsets.only(bottom: context.h(14)),
                        child: _PlanCard(
                          plan: plan,
                          isSelected: controller.selectedPlan.id == plan.id,
                          badge: controller.isCurrentPlan(plan)
                              ? MoreStrings.get('sub_current_plan')
                              : plan.id == MoreController.recommendedPlan
                              ? MoreStrings.get('sub_recommended')
                              : null,
                          onTap: () => controller.selectPlan(plan),
                        ),
                      ),
                  ],
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => Get.toNamed(AppRoutes.termsConditions),
                    child: Text(MoreStrings.get('sub_terms_of_service')),
                  ),
                  TextButton(
                    onPressed: () => Get.toNamed(AppRoutes.privacyPolicy),
                    child: Text(MoreStrings.get('sub_privacy_policy')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The button for the selected plan, always in reach.
class _SwitchBar extends GetView<MoreController> {
  const _SwitchBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.pagePadding,
        context.h(8),
        context.pagePadding,
        context.h(16),
      ),
      child: Obx(() {
        final plan = controller.selectedPlan;
        final isCurrent = controller.isCurrentPlan(plan);
        final testing = controller.planTesting;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (testing)
              Padding(
                padding: EdgeInsets.only(bottom: context.h(8)),
                child: Text(
                  MoreStrings.get('sub_test_note'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: context.sp(14),
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            AppPrimaryButton(
              label: isCurrent
                  ? MoreStrings.get('sub_is_current')
                  : MoreStrings.get(testing ? 'sub_switch' : 'sub_continue', {
                      'plan': plan.localizedName,
                    }),
              isLoading: controller.isSaving.value,
              onPressed: isCurrent ? null : controller.changePlan,
            ),
          ],
        );
      }),
    );
  }
}

/// The plan the account has now.
class _CurrentPlanCard extends GetView<MoreController> {
  const _CurrentPlanCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.w(16)),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(context.w(18)),
      ),
      child: Obx(
        () => Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    MoreStrings.get('sub_current_plan'),
                    style: TextStyle(
                      fontSize: context.sp(14),
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  Text(
                    controller.currentPlan.localizedName,
                    style: TextStyle(
                      fontFamily: AppFonts.title,
                      fontSize: context.sp(22),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    controller.currentPlanSubtitle,
                    style: TextStyle(
                      fontSize: context.sp(14),
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            if (!controller.currentPlan.isFree && !controller.planTesting)
              Text(
                controller.currentPlan.priceLabel,
                style: TextStyle(
                  fontSize: context.sp(18),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One plan to choose; the chosen one has the brown border and the check, as
/// on the Region page.
class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.isSelected,
    required this.onTap,
    this.badge,
  });

  final PlanModel plan;
  final bool isSelected;
  final VoidCallback onTap;

  /// Small label next to the name.
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.w(18));
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: AppColors.paper,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            padding: EdgeInsets.all(context.w(16)),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.cardBorder,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: context.w(8),
                        runSpacing: context.h(4),
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            plan.localizedName,
                            style: TextStyle(
                              fontFamily: AppFonts.title,
                              fontSize: context.sp(19),
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (badge != null) _Badge(badge!),
                        ],
                      ),
                    ),
                    SizedBox(width: context.w(8)),
                    _CheckMark(isSelected: isSelected),
                  ],
                ),
                SizedBox(height: context.h(2)),
                Text(
                  // The name says "Free" already.
                  plan.isFree ? '\$0' : plan.priceWithInterval,
                  style: TextStyle(
                    fontSize: context.sp(16.5),
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: context.h(10)),
                for (final (i, feature) in plan.includes.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : context.h(6)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          size: context.sp(18),
                          color: AppColors.primary,
                        ),
                        SizedBox(width: context.w(8)),
                        Expanded(
                          child: Text(
                            feature,
                            style: TextStyle(
                              fontSize: context.sp(15),
                              color: AppColors.textSecondary,
                            ),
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
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w(10),
        vertical: context.h(3),
      ),
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(context.w(20)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.w(22),
      height: context.w(22),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : null,
        shape: BoxShape.circle,
        border: isSelected ? null : Border.all(color: AppColors.border),
      ),
      child: isSelected
          ? Icon(Icons.check, size: context.sp(14), color: Colors.white)
          : null,
    );
  }
}
