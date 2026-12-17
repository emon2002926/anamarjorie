import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../auth/models/plan_model.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controllers/more_controller.dart';
import '../widgets/more_subpage_scaffold.dart';

/// Stateless Subscription & Pricing screen driven by [MoreController].
class SubscriptionPricingView extends GetView<MoreController> {
  const SubscriptionPricingView({super.key});

  @override
  Widget build(BuildContext context) {
    return MoreSubpageScaffold(
      title: 'Subscription & Pricing',
      body: PullToRefresh(
        onRefresh: () => Future.wait([
          controller.loadProfile(),
          controller.loadPlans(force: true),
        ]),
        child: SingleChildScrollView(
          physics: PullToRefresh.physics,
          padding: EdgeInsets.fromLTRB(
            context.pagePadding,
            context.h(12),
            context.pagePadding,
            context.h(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Obx(
                () => Get.find<SubscriptionController>().isBusy.value
                    ? Padding(
                        padding: EdgeInsets.only(bottom: context.h(12)),
                        child: const LinearProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Obx(
                () => Container(
                  padding: EdgeInsets.all(context.w(18)),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(context.w(14)),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryLight, AppColors.primaryDark],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: context.w(34),
                        height: context.w(34),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          size: context.sp(18),
                          color: AppColors.primaryDark,
                        ),
                      ),
                      SizedBox(width: context.w(14)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CURRENT PLAN',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: context.sp(10.5),
                                letterSpacing: 0.8,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                            SizedBox(height: context.h(3)),
                            Text(
                              controller.currentPlanName.value,
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: context.sp(17),
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: context.h(2)),
                            Text(
                              controller.currentPlanSubtitle,
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: context.sp(12),
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        controller.currentPlanPrice.value,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: context.sp(16),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: context.h(22)),
              Text(
                'Upgrade to access premium features',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: context.sp(17),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: context.h(16)),
              Obx(
                () => Column(
                  children: [
                    if (controller.plans.isEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: context.h(24)),
                        child: controller.isLoadingPlans.value
                            ? const CircularProgressIndicator(
                                color: AppColors.primary,
                              )
                            : TextButton(
                                onPressed: controller.loadPlans,
                                child: const Text(
                                  'Could not load plans. Tap to retry.',
                                ),
                              ),
                      ),
                    for (final plan in controller.plans)
                      Padding(
                        padding: EdgeInsets.only(bottom: context.h(18)),
                        child: _PricingOptionCard(
                          plan: plan,
                          icon: switch (plan.id) {
                            'Monthly' => Icons.emoji_events_rounded,
                            'Yearly' => Icons.workspace_premium_rounded,
                            _ => Icons.star_rounded,
                          },
                          badgeText: controller.savingsBadge(plan),
                          controller: controller,
                        ),
                      ),
                  ],
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: controller.restorePurchases,
                  child: Text(
                    'Restore Purchases',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              SizedBox(height: context.h(8)),
              Text(
                'Payment is charged to your Apple ID or Google Play account at '
                'confirmation of purchase. Subscriptions renew automatically at '
                'the price shown unless cancelled at least 24 hours before the '
                'end of the current period. New subscribers may be eligible for a '
                'free trial. Manage or cancel anytime in your store account '
                'settings.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: context.sp(11),
                  height: 1.4,
                  color: AppColors.textPrimary.withValues(alpha: 0.7),
                ),
              ),
              SizedBox(height: context.h(6)),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => Get.toNamed(AppRoutes.termsConditions),
                    child: const Text('Terms of Service'),
                  ),
                  TextButton(
                    onPressed: () => Get.toNamed(AppRoutes.privacyPolicy),
                    child: const Text('Privacy Policy'),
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

class _PricingOptionCard extends StatelessWidget {
  const _PricingOptionCard({
    required this.plan,
    required this.icon,
    required this.controller,
    this.badgeText,
  });

  final PlanModel plan;
  final IconData icon;
  final MoreController controller;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final radius = context.w(14);
    final iconBox = context.w(44);
    final checkSize = context.w(16);
    return Obx(() {
      final isSelected = controller.currentPlanId.value == plan.id;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(radius),
            child: InkWell(
              onTap: () => controller.selectSubscriptionPlan(plan),
              borderRadius: BorderRadius.circular(radius),
              child: Container(
                padding: EdgeInsets.all(context.w(16)),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.cardBorder,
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
                        icon,
                        color: const Color(0xFFE0B422),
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
                                  plan.name,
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
                                    controller.planPriceLabel(plan),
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
                          for (final f in plan.features)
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
                                      f,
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
          if (badgeText != null)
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
                  badgeText!,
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
    });
  }
}
