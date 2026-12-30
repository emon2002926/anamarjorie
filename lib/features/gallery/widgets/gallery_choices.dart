import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/gallery_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../auth/models/user_model.dart';
import '../../children/widgets/child_avatar.dart';
import '../../more/controllers/more_controller.dart';
import '../controllers/gallery_controller.dart';

/// All media, or only photos, videos or recordings.
class KindTabs extends GetView<GalleryController> {
  const KindTabs({super.key});

  static const _kinds = {
    null: Icons.photo_library_outlined,
    'photo': Icons.photo_outlined,
    'video': Icons.videocam_outlined,
    'audio': Icons.mic_none_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: context.pagePadding),
      // Above and below, the paper is part of the tabs: see [_tab].
      padding: EdgeInsets.symmetric(horizontal: context.w(4)),
      decoration: BoxDecoration(
        color: AppColors.warmPaper,
        borderRadius: BorderRadius.circular(context.w(30)),
        boxShadow: AppColors.warmShadow,
      ),
      // Four fit beside each other. With bigger text each would shrink back by
      // another amount.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.1,
        child: Obx(
          () => Row(
            children: [
              for (final MapEntry(key: kind, value: icon) in _kinds.entries)
                Expanded(
                  // "All Media" is the longest one.
                  flex: kind == null ? 5 : 4,
                  child: _tab(context, kind, icon),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, String? kind, IconData icon) {
    final isOn = controller.kind.value == kind;
    final color = isOn ? AppColors.white : AppColors.textPrimary;
    final edge = context.w(4);
    return Semantics(
      button: true,
      selected: isOn,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => controller.showKind(kind),
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: edge),
            child: Ink(
              decoration: ShapeDecoration(
                color: isOn ? AppColors.warm : Colors.transparent,
                shape: const StadiumBorder(),
              ),
              child: Container(
                // At least 44 high with the paper around it, for the finger.
                constraints: BoxConstraints(
                  minHeight: math.max(context.h(42), 44 - edge * 2),
                ),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: context.w(6)),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        size: context.sp(19),
                        color: isOn ? AppColors.white : AppColors.warm,
                      ),
                      SizedBox(width: context.w(5)),
                      Text(
                        GalleryStrings.get('kind_${kind ?? 'all'}'),
                        style: TextStyle(
                          fontSize: context.sp(14),
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The children and "All Children". More than fit are swiped sideways.
class ChildChoice extends GetView<GalleryController> {
  const ChildChoice({super.key});

  /// Of a photo.
  static const double _size = 66;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final List<ChildModel> children =
          Get.find<MoreController>().user.value?.children ?? const [];
      final chosen = controller.childId.value;
      if (children.isEmpty) return const SizedBox.shrink();
      return LayoutBuilder(
        builder: (context, box) {
          // Up to four fill the page. With more, half a circle shows that the row
          // can be swiped, and "All Children" comes first, or nobody would see
          // that it is chosen.
          final side = context.pagePadding * 0.6;
          final count = children.length + 1;
          final scrolls = count > 4;
          final width = (box.maxWidth - side * 2) / (scrolls ? 3.6 : count);
          final everyone = _circle(
            context,
            width,
            label: GalleryStrings.get('all_children'),
            isOn: chosen == null,
            onTap: () => controller.showChild(null),
            child: Container(
              width: context.w(_size),
              height: context.w(_size),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.warmTint,
              ),
              child: Icon(
                Icons.people_outline_rounded,
                size: context.sp(32),
                color: AppColors.warm,
              ),
            ),
          );
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: side),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (scrolls) everyone,
                for (final child in children)
                  _circle(
                    context,
                    width,
                    label: child.name,
                    isOn: chosen == child.id,
                    onTap: () => controller.showChild(child.id),
                    child: ChildAvatar(
                      size: context.w(_size),
                      name: child.name,
                      photoUrl: child.photoUrl,
                      color: AppColors.warmTintStrong,
                    ),
                  ),
                if (!scrolls) everyone,
              ],
            ),
          );
        },
      );
    });
  }

  Widget _circle(
    BuildContext context,
    double width, {
    required String label,
    required bool isOn,
    required VoidCallback onTap,
    required Widget child,
  }) => SizedBox(
    width: width,
    child: Semantics(
      button: true,
      selected: isOn,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.w(18)),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(context.w(2.5)),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.warmPaper,
                border: Border.all(
                  color: isOn ? AppColors.warm : AppColors.warmBorder,
                  width: 2,
                ),
              ),
              child: child,
            ),
            SizedBox(height: context.h(4)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.w(9),
                vertical: context.h(2),
              ),
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: isOn ? AppColors.warm : null,
              ),
              // A long name gets a little smaller before it is cut off.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width * 1.4),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w700,
                      color: isOn ? AppColors.white : AppColors.textPrimary,
                    ),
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
