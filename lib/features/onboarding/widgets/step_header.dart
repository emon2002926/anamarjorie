import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/onboarding_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_round_button.dart';

/// Top of every sign-up page: back arrow, "Step 2 of 3" and a bar that fills.
class StepHeader extends StatelessWidget {
  const StepHeader({super.key, required this.step, this.onBack});

  /// Region, children's names, account.
  static const int total = 3;

  final int step;

  /// Closes the page when not given.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: context.h(8)),
      child: Row(
        children: [
          AppBackButton(onTap: onBack),
          SizedBox(width: context.w(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  OnboardingStrings.get('step', {
                    'n': '$step',
                    'total': '$total',
                  }),
                  style: TextStyle(
                    fontSize: context.sp(13.5),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: context.h(6)),
                Row(
                  children: [
                    for (var i = 1; i <= total; i++) ...[
                      if (i > 1) SizedBox(width: context.w(6)),
                      Expanded(
                        child: Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: i <= step
                                ? AppColors.primary
                                : AppColors.creamDarker,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
