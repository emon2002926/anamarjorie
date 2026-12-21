import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/storage_service.dart';
import '../../../core/widgets/snakbar/custom_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../auth/models/plan_model.dart';
import '../../auth/models/user_model.dart';
import '../../onboarding/data/onboarding_api.dart';
import '../../onboarding/models/region_model.dart';
import '../data/more_api.dart';
import '../../../core/constants/strings/more_strings.dart';
import '../../../core/constants/strings/common_strings.dart';

/// FAQ accordion item model.
class FaqItem {
  FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;
  final RxBool isExpanded = false.obs;
}

/// Manages profile, account settings, preferences, and legal/FAQ state.
class MoreController extends GetxController {
  MoreController({MoreApi? api, OnboardingApi? regionsApi, ImagePicker? picker})
    : _api = api ?? MoreApi(Get.find<ApiServices>()),
      _regionsApi = regionsApi ?? OnboardingApi(Get.find<ApiServices>()),
      _picker = picker ?? ImagePicker();

  final MoreApi _api;
  final OnboardingApi _regionsApi;
  final ImagePicker _picker;

  // User profile
  final Rxn<UserModel> user = Rxn<UserModel>();
  final RxString userName = ''.obs;
  final RxString userEmail = ''.obs;
  final RxString avatarUrl = ''.obs;
  final RxString currentPlanId = 'Free'.obs;
  final RxString currentPlanName = 'Free'.obs;
  final RxString currentPlanPrice = 'Free'.obs;
  final RxString selectedImageName = ''.obs;
  final RxBool isSaving = false.obs;
  final RxBool isUploadingAvatar = false.obs;

  // Profile Update
  final TextEditingController profileNameController = TextEditingController();
  final TextEditingController profileAddressController =
      TextEditingController();

  // Your Children
  final RxList<TextEditingController> childControllers =
      <TextEditingController>[TextEditingController()].obs;

  // Change Password
  final TextEditingController oldPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final RxBool obscureOldPassword = true.obs;
  final RxBool obscureNewPassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;

  // Region
  final RxList<RegionModel> continents = <RegionModel>[].obs;
  final RxBool isLoadingRegions = false.obs;
  final RxString selectedContinent = ''.obs;

  // Preferences
  final RxBool notificationsEnabled = false.obs;

  // FAQs
  final RxList<FaqItem> faqs = <FaqItem>[].obs;
  final RxBool isLoadingFaqs = false.obs;

  // Legal pages, by slug (about / terms / privacy).
  final RxMap<String, PageModel> pages = <String, PageModel>{}.obs;
  final RxSet<String> failedPages = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  // ── Profile ─────────────────────────────────────────────────────────────

  final profileLoadFailed = false.obs;

  Future<void> loadProfile() async {
    profileLoadFailed.value = false;
    try {
      _applyUser(await _api.fetchMe(), resetChildren: true);
    } catch (_) {
      profileLoadFailed.value = true;
    }
  }

  void _applyUser(UserModel me, {bool resetChildren = false}) {
    user.value = me;
    userName.value = me.displayName;
    userEmail.value = me.email;
    avatarUrl.value = me.avatarUrl;
    notificationsEnabled.value = me.notificationsEnabled;
    selectedContinent.value = me.regionName;
    currentPlanId.value = me.plan.id;
    currentPlanName.value = me.plan.name;
    currentPlanPrice.value = me.plan.priceLabel;
    profileNameController.text = me.fullName;
    profileAddressController.text = me.address;
    if (resetChildren) {
      _setChildFields(me.children.map((c) => c.name).toList());
    }
  }

  /// Called when the Profile screen opens so it shows the saved values.
  void prepareProfileForm() {
    final me = user.value;
    if (me == null) return;
    profileNameController.text = me.fullName;
    profileAddressController.text = me.address;
    selectedImageName.value = '';
  }

  Future<void> saveProfile() async {
    if (isSaving.value) return;
    final name = profileNameController.text.trim();
    if (name.isEmpty) {
      CustomSnackBar.warning(MoreStrings.get('profile_name_warning'));
      return;
    }
    isSaving.value = true;
    try {
      _applyUser(
        await _api.updateProfile(
          fullName: name,
          address: profileAddressController.text.trim(),
        ),
      );
      Get.back();
      CustomSnackBar.success(MoreStrings.get('profile_updated'));
    } catch (_) {
    } finally {
      isSaving.value = false;
    }
  }

  /// Picks a photo from the gallery and uploads it as the avatar right away.
  Future<void> chooseProfileImage() async {
    if (isUploadingAvatar.value) return;
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (file == null) return;
    selectedImageName.value = file.name;
    isUploadingAvatar.value = true;
    try {
      _applyUser(await _api.uploadAvatar(File(file.path)));
      selectedImageName.value = file.name;
      CustomSnackBar.success(MoreStrings.get('profile_photo_updated'));
    } catch (_) {
      selectedImageName.value = '';
    } finally {
      isUploadingAvatar.value = false;
    }
  }

  // ── Region ──────────────────────────────────────────────────────────────

  Future<void> loadRegions({bool force = false}) async {
    // A pull-to-refresh keeps whatever region the user has tapped but not saved.
    if (!force) {
      selectedContinent.value =
          user.value?.regionName ?? selectedContinent.value;
    }
    if (continents.isNotEmpty && !force) return;
    isLoadingRegions.value = true;
    try {
      continents.assignAll(await _regionsApi.fetchRegions());
    } catch (_) {
    } finally {
      isLoadingRegions.value = false;
    }
  }

  void selectContinent(String continent) {
    selectedContinent.value = continent;
  }

  Future<void> saveContinent() async {
    if (isSaving.value) return;
    final region = continents.firstWhereOrNull(
      (r) => r.name == selectedContinent.value,
    );
    if (region == null) {
      CustomSnackBar.warning(MoreStrings.get('region_choose_warning'));
      return;
    }
    isSaving.value = true;
    try {
      _applyUser(await _api.updateProfile(regionId: region.id));
      Get.back();
      CustomSnackBar.success(
        MoreStrings.get('region_updated', {'region': region.name}),
      );
    } catch (_) {
    } finally {
      isSaving.value = false;
    }
  }

  // ── Children ────────────────────────────────────────────────────────────

  void _setChildFields(List<String> names) {
    for (final c in childControllers) {
      c.dispose();
    }
    childControllers.assignAll(
      (names.isEmpty ? [''] : names).map((n) => TextEditingController(text: n)),
    );
  }

  void addChildField() {
    childControllers.add(TextEditingController());
  }

  void removeChildField(int index) {
    if (childControllers.length <= 1) return;
    final ctrl = childControllers.removeAt(index);
    ctrl.dispose();
  }

  Future<void> saveChildren() async {
    if (isSaving.value) return;
    final names = childControllers
        .map((c) => c.text.trim())
        .where((n) => n.isNotEmpty)
        .toList();
    isSaving.value = true;
    try {
      await _api.saveChildren(names);
      Get.back();
      CustomSnackBar.success(MoreStrings.get('children_saved'));
    } catch (_) {
    } finally {
      isSaving.value = false;
    }
  }

  // ── Password & account ──────────────────────────────────────────────────

  Future<void> saveChangedPassword() async {
    if (isSaving.value) return;
    if (oldPasswordController.text.isEmpty) {
      CustomSnackBar.warning(MoreStrings.get('password_enter_current'));
      return;
    }
    if (newPasswordController.text.length < 6 ||
        newPasswordController.text != confirmPasswordController.text) {
      CustomSnackBar.warning(MoreStrings.get('password_mismatch'));
      return;
    }
    isSaving.value = true;
    try {
      await _api.changePassword(
        oldPassword: oldPasswordController.text,
        newPassword: newPasswordController.text,
      );
      oldPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
      Get.back();
      CustomSnackBar.success(MoreStrings.get('password_changed'));
    } catch (_) {
    } finally {
      isSaving.value = false;
    }
  }

  void confirmDeleteAccount() {
    final passwordController = TextEditingController();
    final obscure = true.obs;
    final deleting = false.obs;
    Get.defaultDialog(
      title: MoreStrings.get('delete_title'),
      titleStyle: const TextStyle(
        fontFamily: 'Georgia',
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      content: Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              MoreStrings.get('delete_message'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Georgia',
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: passwordController,
              obscureText: obscure.value,
              decoration: InputDecoration(
                hintText: MoreStrings.get('delete_password_hint'),
                suffixIcon: IconButton(
                  icon: Icon(
                    obscure.value ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () => obscure.toggle(),
                ),
              ),
            ),
          ],
        ),
      ),
      textConfirm: CommonStrings.get('delete'),
      textCancel: CommonStrings.get('cancel'),
      confirmTextColor: Colors.white,
      buttonColor: AppColors.error,
      cancelTextColor: AppColors.textPrimary,
      onConfirm: () async {
        final password = passwordController.text;
        if (password.isEmpty) {
          CustomSnackBar.warning(MoreStrings.get('delete_enter_password'));
          return;
        }
        if (deleting.value) return;
        deleting.value = true;
        try {
          await _api.deleteAccount(password);
          Get.back();
          await _signOut();
          CustomSnackBar.info(MoreStrings.get('delete_done'));
        } catch (_) {
          // Wrong password or network error: keep the dialog open to retry.
        } finally {
          deleting.value = false;
        }
      },
    ).whenComplete(passwordController.dispose);
  }

  Future<void> logOut() => _signOut();

  Future<void> _signOut() async {
    await StorageService.logout();
    Get.offAllNamed(AppRoutes.signIn);
  }

  // ── FAQs ────────────────────────────────────────────────────────────────

  Future<void> loadFaqs({bool force = false}) async {
    if (faqs.isNotEmpty && !force) return;
    isLoadingFaqs.value = true;
    try {
      final items = await _api.fetchFaqs();
      faqs.assignAll(
        items.map((f) => FaqItem(question: f.question, answer: f.answer)),
      );
    } catch (_) {
    } finally {
      isLoadingFaqs.value = false;
    }
  }

  void toggleFaq(int index) {
    faqs[index].isExpanded.value = !faqs[index].isExpanded.value;
  }

  // ── Legal pages ─────────────────────────────────────────────────────────

  Future<void> loadPage(String slug) async {
    failedPages.remove(slug);
    try {
      pages[slug] = await _api.fetchPage(slug);
    } catch (_) {
      failedPages.add(slug);
    }
  }

  // ── Plans ───────────────────────────────────────────────────────────────

  String get currentPlanSubtitle {
    final plan = user.value?.plan;
    if (plan == null || plan.isFree) {
      return MoreStrings.get('sub_basic_features');
    }
    if (plan.interval == null) return MoreStrings.get('sub_active');
    final interval = switch (plan.interval) {
      'month' => MoreStrings.get('sub_interval_month'),
      'year' => MoreStrings.get('sub_interval_year'),
      final other => other!,
    };
    return MoreStrings.get('sub_billed_every', {'interval': interval});
  }

  /// "Save $9.89" on the yearly card, compared with 12 monthly payments.
  String? savingsBadge(PlanModel plan) {
    if (plan.interval != 'year') return null;
    final monthly = PlanModel.catalog.firstWhereOrNull(
      (p) => p.interval == 'month',
    );
    if (monthly == null) return null;
    final saving = monthly.price * 12 - plan.price;
    return saving > 0
        ? MoreStrings.get('sub_save_badge', {
            'amount': saving.toStringAsFixed(2),
          })
        : null;
  }

  @override
  void onClose() {
    profileNameController.dispose();
    profileAddressController.dispose();
    for (final c in childControllers) {
      c.dispose();
    }
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
