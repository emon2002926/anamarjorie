import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../util/screen_size.dart';
import '../text/app_text.dart';

/// Centered empty or error state that can be pulled to refresh.
class FeatureStatusView extends StatelessWidget {
  const FeatureStatusView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onRefresh,
    this.accent,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Future<void> Function() onRefresh;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final color = accent ?? AppColors.brandBlue;

    return RefreshIndicator(
      color: color,
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              SizedBox(
                height: constraints.maxHeight,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.w(32)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: context.w(88),
                        height: context.w(88),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.brandBlueSoft,
                          border: Border.all(color: AppColors.brandBlueMist),
                        ),
                        child: Icon(
                          icon,
                          size: context.sp(40),
                          color: color,
                        ),
                      ),
                      SizedBox(height: context.h(16)),
                      AppText.display(
                        title,
                        size: 18,
                        tracking: -0.3,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: context.h(6)),
                      AppText.body(
                        subtitle,
                        size: 14,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
