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
import '../../favorite/controllers/favorite_controller.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../memories/data/note_drafts.dart';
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

  /// The app is counting or deleting, as opposed to waiting for an answer.
  final RxBool isWaiting = false.obs;

  /// Changes with every page, so a late answer never closes or fills the next one.
  int _page = 0;

  /// The open page is for a child that is not in the app yet.
  bool _isNew = false;

  /// The plan has no room for another child: says so instead of taking a name the
  /// server would refuse. Children who are there already always stay.
  bool _limitReached() {
    final account = Get.find<MoreController>();
    final children = account.user.value?.children;
    final plan = account.currentPlan;
    if (children == null || plan.hasRoomFor(children.length + 1)) return false;
    account.explainLimit(
      ChildrenStrings.get(
        plan.maxChildren == 1 ? 'child_limit_one' : 'child_limit_many',
        {'plan': plan.localizedName, 'n': '${plan.maxChildren}'},
      ),
      account.planWithMoreChildren,
    );
    return true;
  }

  /// The page holds a photo, name or birthday that was not saved.
  bool get isEdited =>
      !isBusy &&
      (newPhoto.value != null ||
          nameController.text.trim() != (child.value?.name ?? '') ||
          birthday.value != child.value?.birthday);

  /// Opens the page of [known], or an empty one to add a child.
  void open([ChildModel? known]) {
    if (known == null && _limitReached()) return;
    final page = ++_page;
    _isNew = known == null;
    child.value = known;
    nameController.text = known?.name ?? '';
    birthday.value = known?.birthday;
    newPhoto.value = null;
    isSaving.value = false;
    isRemoving.value = false;
    isWaiting.value = false;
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
      if (_isNew) {
        // Straight to the diary of the new child.
        Get.find<MemoriesController>().openDiary(saved.id, replace: true);
      } else {
        Get.back();
      }
      CustomSnackBar.success(ChildrenStrings.get('child_saved'));
    } catch (_) {
      // ApiServices shows the reason.
    } finally {
      if (page == _page) isSaving.value = false;
    }
  }

  /// Removes the child of this page, or [listed]. Its diary goes too, so the
  /// question says how much that is.
  Future<void> remove([ChildModel? listed]) async {
    final known = listed ?? child.value;
    if (known == null || isBusy) return;
    final page = _page;
    isRemoving.value = true;
    try {
      isWaiting.value = true;
      final memories = await _api.countMemories(known.id);
      isWaiting.value = false;
      if (page != _page) return;
      final sure = await AppDialog.confirm(
        title: ChildrenStrings.get('child_remove_title', {'name': known.name}),
        message: ChildrenStrings.get(
          switch (memories) {
            0 => 'child_remove_none',
            1 => 'child_remove_one',
            _ => 'child_remove_many',
          },
          {'n': '$memories'},
        ),
        confirmLabel: ChildrenStrings.get('child_remove_confirm'),
        cancelLabel: CommonStrings.get('cancel'),
        destructive: true,
      );
      if (!sure || page != _page) return;
      isWaiting.value = true;
      await _api.remove(known.id);
      NoteDrafts.removeChild(known.id);
      Get.find<MoreController>().changeChildren(
        (children) => children.where((c) => c.id != known.id).toList(),
      );
      // The files of its diary are gone too: how much storage is free now?
      Get.find<MoreController>().loadProfile();
      if (Get.isRegistered<FavoriteController>()) {
        Get.find<FavoriteController>().loadFavorites();
      }
      if (page != _page) return;
      // Neither the child's page nor its diary is there any more.
      Get.until(
        (route) => !const {
          AppRoutes.childInfo,
          AppRoutes.memories,
        }.contains(route.settings.name),
      );
      CustomSnackBar.success(
        ChildrenStrings.get('child_removed', {'name': known.name}),
      );
    } catch (_) {
      // ApiServices shows the reason.
    } finally {
      isRemoving.value = false;
      isWaiting.value = false;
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
