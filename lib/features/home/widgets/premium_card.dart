import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/home_strings.dart';
import '../../../core/util/screen_size.dart';
import '../controllers/home_controller.dart';

/// The way to a bigger plan. Not there for who has the biggest one already.
class PremiumCard extends GetView<HomeController> {
  const PremiumCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final plan = controller.nextPlan;
      if (plan == null) return const SizedBox.shrink();
      final radius = BorderRadius.circular(context.w(22));
      return Padding(
        padding: EdgeInsets.only(top: context.h(18)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: AppColors.warmShadow,
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFE9D4BF), Color(0xFFFBEBDB)],
                  stops: [0, 0.6],
                ),
              ),
              child: InkWell(
                onTap: controller.openPlans,
                child: Stack(
                  children: [
                    const _Picture(
                      asset: 'assets/premium_gift.webp',
                      alignment: Alignment.bottomLeft,
                      width: 0.425,
                    ),
                    const _Picture(
                      asset: 'assets/premium_leaves.webp',
                      alignment: Alignment.bottomRight,
                      width: 0.16,
                    ),
                    Row(
                      children: [
                        const Spacer(flex: 43),
                        Expanded(
                          flex: 57,
                          child: _content(context, plan.localizedName),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _content(BuildContext context, String plan) => Padding(
    padding: EdgeInsets.fromLTRB(
      0,
      context.h(16),
      context.w(14),
      context.h(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          HomeStrings.get('premium_title', {'plan': plan}),
          style: TextStyle(
            fontFamily: AppFonts.title,
            fontSize: context.sp(17),
            fontWeight: FontWeight.w700,
            height: 1.18,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: context.h(5)),
        Text(
          HomeStrings.get('premium_body'),
          style: TextStyle(
            fontSize: context.sp(13.5),
            height: 1.25,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: context.h(10)),
        FilledButton(
          onPressed: controller.openPlans,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.warm,
            minimumSize: Size(0, context.h(38)),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: EdgeInsets.fromLTRB(
              context.w(18),
              context.h(6),
              context.w(10),
              context.h(6),
            ),
            textStyle: TextStyle(
              fontFamily: AppFonts.body,
              fontSize: context.sp(14),
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(HomeStrings.get('premium_button'))),
              SizedBox(width: context.w(4)),
              Icon(Icons.chevron_right_rounded, size: context.sp(18)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Part of the card's art, standing on its lower edge however high it gets.
class _Picture extends StatelessWidget {
  const _Picture({
    required this.asset,
    required this.alignment,
    required this.width,
  });

  final String asset;
  final Alignment alignment;

  /// Share of the card's width.
  final double width;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: Align(
      alignment: alignment,
      child: FractionallySizedBox(
        widthFactor: width,
        child: Image.asset(
          asset,
          fit: BoxFit.fitWidth,
          alignment: Alignment.bottomCenter,
          excludeFromSemantics: true,
        ),
      ),
    ),
  );
}
