import 'package:flutter/material.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/themes/themes.dart';
import '../../../core/widgets/background/app_background.dart';
import '../../../core/widgets/buttons/app_round_button.dart';

/// Shared scaffold for More sub-pages with back button, title, and optional art.
class MoreSubpageScaffold extends StatelessWidget {
  const MoreSubpageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.topRightArtAsset,
    this.bottom,
  });

  final String title;
  final Widget body;
  final String? topRightArtAsset;

  /// Stays at the bottom while [body] scrolls. Messages appear above it.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: warmTheme,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: bottom == null
            ? null
            : SafeArea(
                top: false,
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: context.maxContentWidth,
                    ),
                    child: bottom,
                  ),
                ),
              ),
        body: AppBackground(
          child: Stack(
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
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: context.maxContentWidth,
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            context.pagePadding,
                            context.h(8),
                            context.pagePadding,
                            context.h(8),
                          ),
                          child: Row(
                            children: [
                              const AppBackButton(),
                              SizedBox(width: context.w(14)),
                              Expanded(
                                child: Text(
                                  title,
                                  style: TextStyle(
                                    fontFamily: AppFonts.title,
                                    fontSize: context.sp(22),
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(child: body),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
