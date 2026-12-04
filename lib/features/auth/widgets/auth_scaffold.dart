import 'package:flutter/material.dart';

import '../../../core/screen_size.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_tagline_footer.dart';

/// Shared layout for all authentication and subscription screens.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.topRightArtAsset,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final String? topRightArtAsset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          if (topRightArtAsset != null)
            Positioned(
              top: 0,
              right: 0,
              child: IgnorePointer(
                child: Image.asset(
                  topRightArtAsset!,
                  width: context.w(110),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          SafeArea(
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
                            SizedBox(height: context.h(20)),
                            const _BrandIcon(),
                            SizedBox(height: context.h(18)),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: context.sp(26),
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
                                fontFamily: 'Georgia',
                                fontSize: context.sp(13.5),
                                color: AppColors.textSecondary,
                                height: 1.45,
                              ),
                            ),
                            SizedBox(height: context.h(28)),
                            child,
                            const Spacer(),
                            Padding(
                              padding: EdgeInsets.only(
                                top: context.h(24),
                                bottom: context.h(16),
                              ),
                              child: const AppTaglineFooter(),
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
        ],
      ),
    );
  }
}

class _BrandIcon extends StatelessWidget {
  const _BrandIcon();

  @override
  Widget build(BuildContext context) {
    final size = context.w(96);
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
        'assets/appIcon.png',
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
