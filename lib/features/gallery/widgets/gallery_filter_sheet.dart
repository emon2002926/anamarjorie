import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/gallery_strings.dart';
import '../../../core/util/screen_size.dart';
import '../controllers/gallery_controller.dart';
import '../models/gallery_model.dart';
import 'gallery_month.dart' show itemCount;

/// Only favorites, and the way to a month.
void showGalleryFilter(
  BuildContext context, {
  required ValueChanged<String> onMonth,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  Get.bottomSheet(
    ConstrainedBox(
      constraints: BoxConstraints(maxHeight: context.screenHeight * 0.7),
      child: _Filter(onMonth: onMonth),
    ),
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
  );
}

class _Filter extends StatefulWidget {
  const _Filter({required this.onMonth});

  final ValueChanged<String> onMonth;

  @override
  State<_Filter> createState() => _FilterState();
}

class _FilterState extends State<_Filter> {
  final GalleryController controller = Get.find<GalleryController>();

  /// The months of before stay while the new ones load, or the sheet would
  /// shrink and grow again under the finger.
  List<GalleryMonth> _months = const [];

  @override
  Widget build(BuildContext context) {
    final line = TextStyle(
      fontSize: context.sp(16.5),
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );
    return SafeArea(
      child: Obx(() {
        final now = controller.months.toList();
        final waiting = controller.isLoading.value && now.isEmpty;
        if (!waiting) _months = now;
        return ListView(
          shrinkWrap: true,
          padding: EdgeInsets.symmetric(vertical: context.h(12)),
          children: [
            SwitchListTile(
              value: controller.onlyFavorites.value,
              onChanged: controller.showOnlyFavorites,
              activeTrackColor: AppColors.warm,
              secondary: const Icon(
                Icons.favorite_rounded,
                color: AppColors.heart,
              ),
              title: Text(GalleryStrings.get('filter_favorites'), style: line),
            ),
            if (_months.isNotEmpty) ...[
              Padding(
                padding: EdgeInsets.fromLTRB(
                  context.w(16),
                  context.h(12),
                  context.w(16),
                  context.h(4),
                ),
                child: Text(
                  GalleryStrings.get('filter_month'),
                  style: TextStyle(
                    fontFamily: AppFonts.title,
                    fontSize: context.sp(18),
                    fontWeight: FontWeight.w700,
                    color: AppColors.warm,
                  ),
                ),
              ),
              for (final month in _months)
                ListTile(
                  enabled: !waiting,
                  title: Text(month.title, style: line),
                  trailing: Text(
                    itemCount(month.count),
                    style: TextStyle(
                      fontSize: context.sp(14.5),
                      color: AppColors.textSecondary,
                    ),
                  ),
                  onTap: () {
                    Get.back();
                    widget.onMonth(month.key);
                  },
                ),
            ],
          ],
        );
      }),
    );
  }
}
