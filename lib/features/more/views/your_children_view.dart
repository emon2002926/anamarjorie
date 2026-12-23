import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../controllers/more_controller.dart';
import '../widgets/more_subpage_scaffold.dart';
import '../../../core/constants/strings/more_strings.dart';
import '../../../core/constants/strings/common_strings.dart';

/// Stateless Your Children screen driven by [MoreController].
class YourChildrenView extends GetView<MoreController> {
  const YourChildrenView({super.key});

  @override
  Widget build(BuildContext context) {
    return MoreSubpageScaffold(
      title: MoreStrings.get('children_title'),
      body: PullToRefresh(
        onRefresh: controller.loadProfile,
        child: SingleChildScrollView(
          physics: PullToRefresh.physics,
          padding: EdgeInsets.fromLTRB(
            context.pagePadding,
            context.h(12),
            context.pagePadding,
            context.h(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                MoreStrings.get('children_subtitle'),
                style: TextStyle(
                  fontSize: context.sp(15.5),
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              SizedBox(height: context.h(18)),
              Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < controller.childControllers.length; i++)
                      Padding(
                        padding: EdgeInsets.only(bottom: context.h(12)),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.w(12),
                            vertical: context.h(6),
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.paper,
                            borderRadius: BorderRadius.circular(context.w(16)),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: context.w(18),
                                backgroundColor: AppColors.primary,
                                child: Icon(
                                  Icons.person_outline_rounded,
                                  color: Colors.white,
                                  size: context.sp(18),
                                ),
                              ),
                              SizedBox(width: context.w(12)),
                              Expanded(
                                child: TextField(
                                  controller: controller.childControllers[i],
                                  textCapitalization: TextCapitalization.words,
                                  style: TextStyle(
                                    fontSize: context.sp(16.5),
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: MoreStrings.get('children_hint'),
                                    // The row around it is the box; the theme
                                    // would draw a second one.
                                    filled: false,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    hintStyle: TextStyle(
                                      fontSize: context.sp(16.5),
                                      color: AppColors.textHint,
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: context.h(10),
                                    ),
                                    isDense: true,
                                  ),
                                ),
                              ),
                              if (controller.childControllers.length > 1)
                                IconButton(
                                  onPressed: () =>
                                      controller.removeChildField(i),
                                  icon: Icon(
                                    Icons.close,
                                    size: context.sp(18),
                                    color: AppColors.textHint,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    TextButton.icon(
                      onPressed: controller.addChildField,
                      icon: const Icon(Icons.add_rounded),
                      label: Text(MoreStrings.get('children_add')),
                    ),
                  ],
                ),
              ),
              SizedBox(height: context.h(28)),
              Obx(
                () => AppPrimaryButton(
                  label: CommonStrings.get('save'),
                  isLoading: controller.isSaving.value,
                  onPressed: controller.saveChildren,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
