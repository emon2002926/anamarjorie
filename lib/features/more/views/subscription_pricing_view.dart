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
import '../widgets/warm_panel.dart';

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
              SizedBox(height: context.h(4)),
              Text(
                MoreStrings.get('sub_per_child'),
                style: TextStyle(
                  fontSize: context.sp(14.5),
                  height: 1.35,
                  color: AppColors.warmMuted,
                ),
              ),
              SizedBox(height: context.h(14)),
              const _IntervalSwitch(),
              SizedBox(height: context.h(14)),
              Obx(
                () => Column(
                  children: [
                    for (final plan in controller.plans)
                      Padding(
                        padding: EdgeInsets.only(bottom: context.h(14)),
                        child: _PlanCard(
                          plan: plan,
                          yearly: controller.showsYearly.value,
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

/// The prices for a month or for a year.
class _IntervalSwitch extends GetView<MoreController> {
  const _IntervalSwitch();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.w(4)),
      decoration: BoxDecoration(
        color: AppColors.warmTintStrong,
        borderRadius: BorderRadius.circular(context.w(26)),
      ),
      child: Obx(
        () => Row(
          children: [
            for (final yearly in const [false, true])
              Expanded(
                child: Semantics(
                  selected: controller.showsYearly.value == yearly,
                  child: TextButton(
                    onPressed: () => controller.showsYearly.value = yearly,
                    style: TextButton.styleFrom(
                      backgroundColor: controller.showsYearly.value == yearly
                          ? AppColors.warm
                          : null,
                      foregroundColor: controller.showsYearly.value == yearly
                          ? AppColors.white
                          : AppColors.textPrimary,
                      minimumSize: Size(0, context.h(42)),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: const StadiumBorder(),
                      textStyle: TextStyle(
                        fontFamily: AppFonts.body,
                        fontSize: context.sp(15.5),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        MoreStrings.get(yearly ? 'sub_yearly' : 'sub_monthly'),
                      ),
                    ),
                  ),
                ),
              ),
          ],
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
                    color: AppColors.warmMuted,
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
    return WarmPanel(
      color: AppColors.warm,
      child: Padding(
        padding: EdgeInsets.all(context.w(16)),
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
      ),
    );
  }
}

/// One plan to choose; the chosen one has the brown border and the check, as
/// on the Region page.
class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.yearly,
    required this.isSelected,
    required this.onTap,
    this.badge,
  });

  final PlanModel plan;

  /// Shows the price of a year.
  final bool yearly;
  final bool isSelected;
  final VoidCallback onTap;

  /// Small label next to the name.
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: WarmPanel(
        isSelected: isSelected,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(context.w(16)),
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
              Wrap(
                spacing: context.w(10),
                runSpacing: context.h(4),
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    plan.priceFor(yearly: yearly),
                    style: TextStyle(
                      fontSize: context.sp(16.5),
                      fontWeight: FontWeight.w700,
                      color: AppColors.warm,
                    ),
                  ),
                  if (yearly && plan.yearlySaving > 0)
                    _Badge(
                      MoreStrings.get('sub_save', {
                        'n': '${plan.yearlySaving}',
                      }),
                    ),
                ],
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
                        color: AppColors.warm,
                      ),
                      SizedBox(width: context.w(8)),
                      Expanded(
                        child: Text(
                          feature,
                          style: TextStyle(
                            fontSize: context.sp(15),
                            color: AppColors.warmMuted,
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
        color: AppColors.warmTintStrong,
        borderRadius: BorderRadius.circular(context.w(20)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: FontWeight.w700,
          color: AppColors.warm,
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
        color: isSelected ? AppColors.warm : null,
        shape: BoxShape.circle,
        border: isSelected
            ? null
            : Border.all(color: AppColors.warm.withValues(alpha: 0.4)),
      ),
      child: isSelected
          ? Icon(Icons.check, size: context.sp(14), color: Colors.white)
          : null,
    );
  }
}
