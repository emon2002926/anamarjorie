import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_round_button.dart';
import '../../../core/widgets/dialogs/app_action_sheet.dart';
import '../../auth/models/user_model.dart';
import '../../children/controllers/child_controller.dart';
import '../../children/widgets/child_avatar.dart';
import '../../children/widgets/view_child_photo.dart';
import '../controllers/memories_controller.dart';

/// Whose diary it is: back, photo, name, and the menu for the child.
class DiaryHeader extends GetView<MemoriesController> {
  const DiaryHeader({super.key});

  void _showMenu(BuildContext context, ChildModel child) {
    final children = Get.find<ChildController>();
    showAppActionSheet(context, [
      AppAction(
        icon: Icons.edit_outlined,
        label: MemoriesStrings.get('child_edit', {'name': child.name}),
        onTap: () => children.open(child),
      ),
      AppAction(
        icon: Icons.delete_outline_rounded,
        label: MemoriesStrings.get('child_remove', {'name': child.name}),
        onTap: () => children.remove(child),
        destructive: true,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.w(16),
        context.h(8),
        context.w(16),
        context.h(12),
      ),
      child: Obx(() {
        final child = controller.child;
        return Row(
          children: [
            const AppBackButton(),
            SizedBox(width: context.w(12)),
            ViewChildPhoto(
              child: child,
              circle: Container(
                padding: EdgeInsets.all(context.w(3)),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.warmPaper,
                  boxShadow: AppColors.warmShadow,
                ),
                child: ChildAvatar(
                  size: context.w(70),
                  name: child?.name ?? '',
                  photoUrl: child?.photoUrl ?? '',
                  color: AppColors.warmTintStrong,
                ),
              ),
            ),
            SizedBox(width: context.w(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child?.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.title,
                      fontSize: context.sp(25),
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: CustomPaint(
                      painter: const _Stroke(),
                      child: Padding(
                        padding: EdgeInsets.only(bottom: context.h(7)),
                        child: Row(
                          children: [
                            Text(
                              MemoriesStrings.get('memories_title'),
                              style: TextStyle(
                                fontFamily: AppFonts.title,
                                fontSize: context.sp(16.5),
                                fontStyle: FontStyle.italic,
                                color: AppColors.warm,
                              ),
                            ),
                            SizedBox(width: context.w(6)),
                            Icon(
                              Icons.favorite_border_rounded,
                              size: context.sp(18),
                              color: AppColors.warm,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: context.w(8)),
            AppRoundButton(
              icon: Icons.more_horiz_rounded,
              tooltip: MemoriesStrings.get('detail_options'),
              onTap: child == null ? null : () => _showMenu(context, child),
            ),
          ],
        );
      }),
    );
  }
}

/// A line under the word, as if drawn by hand.
class _Stroke extends CustomPainter {
  const _Stroke();

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - 3;
    canvas.drawPath(
      Path()
        ..moveTo(0, y)
        ..cubicTo(
          size.width * 0.3,
          y + 4,
          size.width * 0.6,
          y - 4,
          size.width,
          y - 1,
        ),
      Paint()
        ..color = AppColors.warm.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.3,
    );
  }

  @override
  bool shouldRepaint(_Stroke old) => false;
}
