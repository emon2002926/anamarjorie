import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/home_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../auth/models/user_model.dart';
import '../../children/widgets/child_avatar.dart';
import '../controllers/home_controller.dart';

/// The children with their photos, and a place to add one. More than fit next
/// to each other can be swiped.
class MyChildren extends GetView<HomeController> {
  const MyChildren({super.key});

  /// Circles next to each other without swiping.
  static const _fitting = 3;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final children = controller.children;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  HomeStrings.get('my_children'),
                  style: TextStyle(
                    fontFamily: AppFonts.title,
                    fontSize: context.sp(22),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: controller.manageChildren,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.warm,
                  padding: EdgeInsets.only(left: context.w(10)),
                ),
                child: Row(
                  children: [
                    Text(HomeStrings.get('manage')),
                    Icon(Icons.chevron_right_rounded, size: context.sp(20)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: context.h(6)),
          LayoutBuilder(
            builder: (context, box) => _circles(context, children, box),
          ),
        ],
      );
    });
  }

  Widget _circles(
    BuildContext context,
    List<ChildModel>? children,
    BoxConstraints box,
  ) {
    // Not known yet: only the places, nothing to tap by mistake.
    if (children == null) {
      return Row(
        children: [
          for (var i = 0; i < _fitting; i++)
            const Expanded(child: _Circle(label: '', child: null)),
        ],
      );
    }
    final fits = children.length < _fitting;
    // When it can be swiped, half a circle at the edge shows that.
    final width = box.maxWidth / (fits ? _fitting : _fitting + 0.4);
    final circles = [
      for (final child in children)
        SizedBox(
          width: width,
          child: _Circle(
            label: child.name,
            onTap: () => controller.openChild(child),
            child: ChildAvatar(
              size: _Circle.size(context),
              name: child.name,
              photoUrl: child.photoUrl,
              color: AppColors.warmTintStrong,
            ),
          ),
        ),
      SizedBox(
        width: width,
        child: _Circle(
          label: HomeStrings.get('add_child'),
          onTap: controller.openChild,
          child: Icon(
            Icons.add_rounded,
            size: context.sp(30),
            color: AppColors.warm,
          ),
        ),
      ),
    ];
    return fits
        ? Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: circles,
          )
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            // The circles may run up to the edge of the screen.
            clipBehavior: Clip.none,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: circles,
            ),
          );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.label, required this.child, this.onTap});

  final String label;

  /// Null while the children are loading.
  final Widget? child;
  final VoidCallback? onTap;

  static double size(BuildContext context) => context.w(72);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.w(18)),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.w(4),
            vertical: context.h(4),
          ),
          child: Column(
            children: [
              Container(
                width: size(context),
                height: size(context),
                alignment: Alignment.center,
                foregroundDecoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.warmBorder, width: 1.5),
                ),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.warmTint,
                ),
                child: child,
              ),
              SizedBox(height: context.h(6)),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: context.sp(14.5),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
