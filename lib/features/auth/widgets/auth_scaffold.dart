import 'package:flutter/material.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/widgets/background/app_background.dart';
import '../../../core/widgets/buttons/app_round_button.dart';
import '../../../core/widgets/language_selector.dart';
import '../../onboarding/widgets/step_header.dart';
import 'auth_tagline_footer.dart';

/// Shared layout for all authentication and subscription screens.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.step,
    this.showLanguageButton = false,
  });

  final String title;
  final String subtitle;
  final Widget child;

  /// Set on the last sign-up step: shows "Step 3 of 3" instead of the logo.
  final int? step;
  final bool showLanguageButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: context.w(24)),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                      maxWidth: context.maxContentWidth,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          _top(context),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppFonts.title,
                              fontSize: context.sp(27),
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: context.h(10)),
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: context.sp(15.5),
                              color: AppColors.textSecondary,
                              height: 1.45,
                            ),
                          ),
                          SizedBox(height: context.h(26)),
                          child,
                          const Spacer(),
                          Padding(
                            padding: EdgeInsets.only(
                              top: context.h(24),
                              bottom: context.h(16),
                            ),
                            child: const AuthTaglineFooter(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _top(BuildContext context) {
    if (step != null) {
      return Padding(
        padding: EdgeInsets.only(bottom: context.h(26)),
        child: StepHeader(step: step!),
      );
    }
    return Column(
      children: [
        SizedBox(
          height: context.w(44) + context.h(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (Navigator.of(context).canPop()) const AppBackButton(),
              const Spacer(),
              if (showLanguageButton) const LanguageButton(),
            ],
          ),
        ),
        const _BrandIcon(),
        SizedBox(height: context.h(18)),
      ],
    );
  }
}

class _BrandIcon extends StatelessWidget {
  const _BrandIcon();

  @override
  Widget build(BuildContext context) {
    final size = context.w(92);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.w(22)),
        color: AppColors.iconSurface,
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.08),
            blurRadius: context.w(14),
            offset: Offset(0, context.h(6)),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/appIcon.webp',
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Center(
          child: Icon(
            Icons.favorite_rounded,
            size: context.sp(38),
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
