import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/screen_size.dart';
import '../../../core/theme/app_colors.dart';
import '../controllers/more_controller.dart';
import '../widgets/more_subpage_scaffold.dart';

/// Stateless Subscription & Pricing screen driven by [MoreController].
class SubscriptionPricingView extends GetView<MoreController> {
  const SubscriptionPricingView({super.key});

  @override
  Widget build(BuildContext context) {
    return MoreSubpageScaffold(
      title: 'Subscription & Pricing',
      body: SingleChildScrollView(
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
              () => Container(
                padding: EdgeInsets.all(context.w(18)),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(context.w(14)),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryLight,
                      AppColors.primaryDark,
                    ],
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
                            '10 month left',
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
            _PricingOptionCard(
              title: 'Silver',
              price: '\$4.99',
              icon: Icons.star_rounded,
              features: const [
                'Perfect for short-term users',
                'Perfect for short-term users',
                'Perfect for short-term users',
              ],
              controller: controller,
            ),
            SizedBox(height: context.h(16)),
            _PricingOptionCard(
              title: 'Platinum',
              price: '\$13.99',
              icon: Icons.emoji_events_rounded,
              features: const [
                'Perfect for short-term users',
                'Perfect for short-term users',
              ],
              controller: controller,
            ),
            SizedBox(height: context.h(18)),
            _PricingOptionCard(
              title: 'Gold',
              price: '\$49.99',
              icon: Icons.workspace_premium_rounded,
              badgeText: 'Save \$9.99',
              features: const [
                'Perfect for short-term users',
              ],
              controller: controller,
            ),
          ],
        ),
      ),
    );
  }
}

class _PricingOptionCard extends StatelessWidget {
  const _PricingOptionCard({
    required this.title,
    required this.price,
    required this.icon,
    required this.features,
    required this.controller,
    this.badgeText,
  });

  final String title;
  final String price;
  final IconData icon;
  final List<String> features;
  final MoreController controller;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final radius = context.w(14);
    final iconBox = context.w(44);
    final checkSize = context.w(16);
    return Obx(() {
      final isSelected = controller.currentPlanName.value == title;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(radius),
            child: InkWell(
              onTap: () => controller.selectSubscriptionPlan(title, price),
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
                                  title,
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
                              Text(
                                price,
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: context.sp(15),
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: context.h(10)),
                          for (final f in features)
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
