import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/strings/children_strings.dart';
import '../../../core/constants/strings/common_strings.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/widgets/dialogs/app_dialog.dart';
import '../../../core/widgets/snakbar/custom_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../auth/models/user_model.dart';
import '../../more/controllers/more_controller.dart';
import '../data/children_api.dart';

/// The page of one child: photo, name and birthday. The list of all children is
/// part of the account in [MoreController].
class ChildController extends GetxController {
  ChildController({ChildrenApi? api, ImagePicker? picker})
    : _api = api ?? ChildrenApi(Get.find<ApiServices>()),
      _picker = picker ?? ImagePicker();

  final ChildrenApi _api;
  final ImagePicker _picker;

  final TextEditingController nameController = TextEditingController();
  final Rxn<DateTime> birthday = Rxn<DateTime>();

  /// The child as it is on the server; null while adding a new one.
  final Rxn<ChildModel> child = Rxn<ChildModel>();

  /// Chosen on this page and not sent yet.
  final Rxn<File> newPhoto = Rxn<File>();

  final RxBool isSaving = false.obs;
  final RxBool isRemoving = false.obs;
  bool get isBusy => isSaving.value || isRemoving.value;

  /// Changes with every page, so a late answer never closes or fills the next one.
  int _page = 0;

  /// Opens the page of [known], or an empty one to add a child.
  void open([ChildModel? known]) {
    final page = ++_page;
    child.value = known;
    nameController.text = known?.name ?? '';
    birthday.value = known?.birthday;
    newPhoto.value = null;
    isSaving.value = false;
    isRemoving.value = false;
    Get.toNamed(AppRoutes.childInfo)?.whenComplete(() {
      if (_page == page) _page++;
    });
  }

  Future<void> choosePhoto() async {
    if (isBusy) return;
    final page = _page;
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (file != null && page == _page) newPhoto.value = File(file.path);
  }

  Future<void> save() async {
    if (isBusy) return;
    final name = nameController.text.trim();
    if (name.isEmpty) {
      CustomSnackBar.warning(ChildrenStrings.get('child_name_missing'));
      return;
    }
    final page = _page;
    final photo = newPhoto.value;
    final known = child.value;
    isSaving.value = true;
    try {
      final saved = known == null
          ? await _api.add(name: name, birthday: birthday.value)
          : await _api.update(known.id, name: name, birthday: birthday.value);
      _show(saved);
      // Should the photo fail, saving again must not add the child twice.
      if (page == _page) child.value = saved;
      if (photo != null) _show(await _api.uploadPhoto(saved.id, photo));
      if (page != _page) return;
      Get.back();
      CustomSnackBar.success(ChildrenStrings.get('child_saved'));
    } catch (_) {
      // ApiServices shows the reason.
    } finally {
      if (page == _page) isSaving.value = false;
    }
  }

  Future<void> remove() async {
    final known = child.value;
    if (known == null || isBusy) return;
    final page = _page;
    final sure = await AppDialog.confirm(
      title: ChildrenStrings.get('child_remove_title', {'name': known.name}),
      message: ChildrenStrings.get('child_remove_body'),
      confirmLabel: ChildrenStrings.get('child_remove_confirm'),
      cancelLabel: CommonStrings.get('cancel'),
      destructive: true,
    );
    if (!sure || page != _page) return;
    isRemoving.value = true;
    try {
      await _api.remove(known.id);
      Get.find<MoreController>().changeChildren(
        (children) => children.where((c) => c.id != known.id).toList(),
      );
      if (page != _page) return;
      Get.back();
      CustomSnackBar.success(
        ChildrenStrings.get('child_removed', {'name': known.name}),
      );
    } catch (_) {
    } finally {
      if (page == _page) isRemoving.value = false;
    }
  }

  void _show(ChildModel saved) => Get.find<MoreController>().changeChildren(
    (children) => children.any((c) => c.id == saved.id)
        ? [for (final c in children) c.id == saved.id ? saved : c]
        : [...children, saved],
  );

  @override
  void onClose() {
    _page++;
    nameController.dispose();
    super.onClose();
  }
}
