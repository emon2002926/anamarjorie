import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/children_strings.dart';
import '../../../core/constants/strings/common_strings.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_primary_button.dart';
import '../../../core/widgets/dialogs/discard_guard.dart';
import '../../../core/widgets/text/text_field/AppTextFiled.dart';
import '../../auth/models/user_model.dart';
import '../../more/widgets/more_subpage_scaffold.dart';
import '../controllers/child_controller.dart';
import '../widgets/child_avatar.dart';

/// Photo, name and birthday of one child, or of a new one.
class ChildInfoView extends GetView<ChildController> {
  const ChildInfoView({super.key});

  @override
  Widget build(BuildContext context) {
    final page = Obx(
      () => MoreSubpageScaffold(
        title: ChildrenStrings.get(
          controller.child.value == null ? 'child_new' : 'child_edit',
        ),
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            context.pagePadding,
            context.h(12),
            context.pagePadding,
            context.h(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Photo(),
              SizedBox(height: context.h(14)),
              AppTextField(
                fillColor: AppColors.warmPaper,
                label: ChildrenStrings.get('child_name'),
                hintText: ChildrenStrings.get('child_name_hint'),
                controller: controller.nameController,
                prefixIcon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
              ),
              SizedBox(height: context.h(16)),
              const _Birthday(),
              SizedBox(height: context.h(28)),
              Obx(
                () => AppPrimaryButton(
                  label: CommonStrings.get('save'),
                  isLoading: controller.isSaving.value,
                  onPressed: controller.isBusy ? null : controller.save,
                ),
              ),
              Obx(
                () => controller.child.value == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: EdgeInsets.only(top: context.h(10)),
                        child: TextButton(
                          onPressed: controller.isBusy
                              ? null
                              : controller.remove,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.error,
                          ),
                          child: controller.isWaiting.value
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: AppColors.error,
                                  ),
                                )
                              : Text(ChildrenStrings.get('child_remove')),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
    return Obx(() {
      // Read here so that a new photo or birthday also counts as a change.
      controller.newPhoto.value;
      controller.birthday.value;
      controller.child.value;
      controller.isSaving.value;
      controller.isRemoving.value;
      return DiscardGuard(
        watch: [controller.nameController],
        isDirty: () => controller.isEdited,
        child: page,
      );
    });
  }
}

class _Photo extends GetView<ChildController> {
  const _Photo();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final child = controller.child.value;
      final file = controller.newPhoto.value;
      final hasPhoto = file != null || (child?.photoUrl ?? '').isNotEmpty;
      return Column(
        children: [
          GestureDetector(
            onTap: controller.choosePhoto,
            // The button below says the same to a screen reader.
            excludeFromSemantics: true,
            child: ChildAvatar(
              size: context.w(116),
              color: AppColors.warmTintStrong,
              name: child?.name ?? '',
              photoUrl: child?.photoUrl ?? '',
              file: file,
            ),
          ),
          SizedBox(height: context.h(6)),
          TextButton.icon(
            onPressed: controller.choosePhoto,
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(
              ChildrenStrings.get(
                hasPhoto ? 'child_photo_change' : 'child_photo_add',
              ),
            ),
          ),
        ],
      );
    });
  }
}

/// Looks like the text field above it, but opens a calendar. The age is worked
/// out from the birthday, so it never gets old itself.
class _Birthday extends GetView<ChildController> {
  const _Birthday();

  Future<void> _choose(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final today = AppDate.today();
    final known = controller.birthday.value;
    final date = await showDatePicker(
      context: context,
      initialDate: known == null || known.isAfter(today) ? today : known,
      firstDate: DateTime(today.year - 100),
      lastDate: today,
      helpText: ChildrenStrings.get('child_birthday'),
      // The year is the longest way to go in a calendar.
      initialDatePickerMode: known == null
          ? DatePickerMode.year
          : DatePickerMode.day,
    );
    if (date != null) controller.birthday.value = date;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final birthday = controller.birthday.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ChildrenStrings.get('child_birthday'),
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w600,
              color: AppColors.inputLabel,
            ),
          ),
          SizedBox(height: context.h(8)),
          Material(
            color: AppColors.warmPaper,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.w(14)),
              side: const BorderSide(color: AppColors.warmBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _choose(context),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: context.h(52)),
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
                      child: Icon(
                        Icons.cake_outlined,
                        size: context.sp(20),
                        color: AppColors.inputIcon,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        birthday == null
                            ? ChildrenStrings.get('child_birthday_hint')
                            : AppDate.long(birthday),
                        style: TextStyle(
                          fontSize: context.sp(16),
                          color: birthday == null
                              ? AppColors.inputHint
                              : AppColors.inputText,
                        ),
                      ),
                    ),
                    if (birthday != null)
                      IconButton(
                        tooltip: ChildrenStrings.get('child_birthday_clear'),
                        onPressed: () => controller.birthday.value = null,
                        icon: Icon(
                          Icons.close_rounded,
                          size: context.sp(20),
                          color: AppColors.inputIcon,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (birthday != null)
            Padding(
              padding: EdgeInsets.only(left: context.w(4), top: context.h(8)),
              child: Text(
                ChildrenStrings.get('child_age', {
                  'age': ChildModel.ageOn(AppDate.today(), birthday),
                }),
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.w600,
                  color: AppColors.warm,
                ),
              ),
            ),
        ],
      );
    });
  }
}
