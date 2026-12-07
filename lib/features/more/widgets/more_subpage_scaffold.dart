import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';

/// Shared scaffold for More sub-pages with back button, title, and optional art.
class MoreSubpageScaffold extends StatelessWidget {
  const MoreSubpageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.topRightArtAsset,
  });

  final String title;
  final Widget body;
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
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.maxContentWidth),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        context.w(8),
                        context.h(8),
                        context.pagePadding,
                        context.h(8),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: Get.back,
                            icon: Icon(
                              Icons.chevron_left_rounded,
                              size: context.sp(28),
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(width: context.w(4)),
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: context.sp(19),
                                fontWeight: FontWeight.w500,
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
    );
  }
}
