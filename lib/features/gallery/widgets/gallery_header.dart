import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/gallery_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_round_button.dart';
import '../controllers/gallery_controller.dart';
import 'gallery_filter_sheet.dart';

/// The name of the page with search and filter; the search field opens under it.
class GalleryHeader extends GetView<GalleryController> {
  const GalleryHeader({super.key, required this.onMonth});

  /// A month was chosen in the filter.
  final ValueChanged<String> onMonth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.pagePadding,
        context.h(12),
        context.pagePadding,
        context.h(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _title(context)),
              SizedBox(width: context.w(10)),
              Obx(
                () => AppRoundButton(
                  icon: controller.isSearching.value
                      ? Icons.close_rounded
                      : Icons.search_rounded,
                  tooltip: GalleryStrings.get(
                    controller.isSearching.value ? 'search_close' : 'search',
                  ),
                  onTap: () => controller.isSearching.value
                      ? controller.closeSearch()
                      : controller.isSearching.value = true,
                ),
              ),
              SizedBox(width: context.w(8)),
              Obx(
                () => Badge(
                  isLabelVisible: controller.onlyFavorites.value,
                  backgroundColor: AppColors.heart,
                  smallSize: context.w(11),
                  child: AppRoundButton(
                    icon: Icons.tune_rounded,
                    tooltip: GalleryStrings.get('filter'),
                    onTap: () => showGalleryFilter(context, onMonth: onMonth),
                  ),
                ),
              ),
            ],
          ),
          _subtitle(context),
          Obx(
            () => controller.isSearching.value
                ? Padding(
                    padding: EdgeInsets.only(top: context.h(12)),
                    child: const _SearchField(),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _title(BuildContext context) => Text(
    GalleryStrings.get('title'),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontFamily: AppFonts.title,
      fontSize: context.sp(30),
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: AppColors.textPrimary,
    ),
  );

  Widget _subtitle(BuildContext context) => Text.rich(
    TextSpan(
      // The heart stays with the last word.
      text: '${GalleryStrings.get('subtitle')}\u00A0',
      children: [
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Icon(
            Icons.favorite_border_rounded,
            size: context.sp(16),
            color: AppColors.warm,
          ),
        ),
      ],
    ),
    style: TextStyle(
      fontSize: context.sp(14),
      height: 1.3,
      color: AppColors.textSecondary,
    ),
  );
}

class _SearchField extends GetView<GalleryController> {
  const _SearchField();

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller.searchController,
    autofocus: true,
    textInputAction: TextInputAction.search,
    onChanged: controller.searchFor,
    onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
    style: TextStyle(fontSize: context.sp(16), color: AppColors.textPrimary),
    decoration: InputDecoration(
      hintText: GalleryStrings.get('search_hint'),
      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.warm),
      filled: true,
      fillColor: AppColors.warmPaper,
      contentPadding: EdgeInsets.symmetric(vertical: context.h(12)),
    ),
  );
}
