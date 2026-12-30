import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/children_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../auth/models/user_model.dart';
import '../../more/controllers/more_controller.dart';
import '../../more/widgets/more_subpage_scaffold.dart';
import '../../more/widgets/warm_panel.dart';
import '../controllers/child_controller.dart';
import '../widgets/child_avatar.dart';
import '../widgets/view_child_photo.dart';

/// All children of the account. A tap opens the page of one child; a tap on the
/// photo shows it over the whole screen.
class ChildrenView extends GetView<ChildController> {
  const ChildrenView({super.key});

  @override
  Widget build(BuildContext context) {
    final account = Get.find<MoreController>();
    return MoreSubpageScaffold(
      title: ChildrenStrings.get('children_title'),
      bottom: Padding(
        padding: EdgeInsets.fromLTRB(
          context.pagePadding,
          context.h(8),
          context.pagePadding,
          context.h(16),
        ),
        child: AppPrimaryButton(
          label: ChildrenStrings.get('children_add'),
          onPressed: () => controller.open(),
        ),
      ),
      body: PullToRefresh(
        onRefresh: account.loadProfile,
        child: SingleChildScrollView(
          physics: PullToRefresh.physics,
          padding: EdgeInsets.fromLTRB(
            context.pagePadding,
            context.h(12),
            context.pagePadding,
            context.h(20),
          ),
          child: Obx(() {
            final children = account.user.value?.children;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (account.profileLoadFailed.value) ...[
                  RefreshError(onRetry: account.loadProfile),
                  SizedBox(height: context.h(12)),
                ],
                Text(
                  ChildrenStrings.get(
                    children != null && children.isEmpty
                        ? 'children_empty'
                        : 'children_subtitle',
                  ),
                  style: TextStyle(
                    fontSize: context.sp(15.5),
                    color: AppColors.warmMuted,
                    height: 1.45,
                  ),
                ),
                SizedBox(height: context.h(18)),
                if (children != null && children.isNotEmpty)
                  WarmPanel(
                    child: Column(
                      children: [
                        for (final (i, child) in children.indexed) ...[
                          if (i > 0)
                            Divider(
                              indent: context.w(80),
                              endIndent: context.w(16),
                            ),
                          _ChildRow(
                            child: child,
                            onTap: () => controller.open(child),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _ChildRow extends StatelessWidget {
  const _ChildRow({required this.child, required this.onTap});

  final ChildModel child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.w(14),
          vertical: context.h(12),
        ),
        child: Row(
          children: [
            ViewChildPhoto(
              child: child,
              circle: ChildAvatar(
                size: context.w(52),
                color: AppColors.warmTintStrong,
                name: child.name,
                photoUrl: child.photoUrl,
              ),
            ),
            SizedBox(width: context.w(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(17),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: context.h(2)),
                  Text(
                    child.age ?? ChildrenStrings.get('children_no_birthday'),
                    style: TextStyle(
                      fontSize: context.sp(14.5),
                      color: AppColors.warmMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: context.sp(21),
              color: AppColors.warm,
            ),
          ],
        ),
      ),
    );
  }
}
