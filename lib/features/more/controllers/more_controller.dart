import 'dart:io';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/language_controller.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/storage_service.dart';
import '../../../core/widgets/dialogs/app_dialog.dart';
import '../../../core/widgets/snakbar/custom_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../auth/models/plan_model.dart';
import '../../auth/models/user_model.dart';
import '../../onboarding/data/onboarding_api.dart';
import '../../favorite/controllers/favorite_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../memories/data/note_drafts.dart';
import '../../onboarding/models/region_model.dart';
import '../data/more_api.dart';
import '../widgets/delete_account_dialog.dart';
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
  PlanModel get currentPlan => user.value?.plan ?? PlanModel.free;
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
    loadPlans();
    // Region names and questions come from the server in the app's language.
    _languageWorker = ever<String>(Get.find<LanguageController>().code, (_) {
      continents.clear();
      faqs.clear();
      pages.clear();
      loadProfile();
    });
  }

  Worker? _languageWorker;

  // ── Profile ─────────────────────────────────────────────────────────────

  final profileLoadFailed = false.obs;

  Future<void> loadProfile() async {
    profileLoadFailed.value = false;
    try {
      _applyUser(await _api.fetchMe());
    } catch (_) {
      profileLoadFailed.value = true;
    }
  }

  /// Shows [me] everywhere. Fields the user is editing keep what was typed: a
  /// new photo or a refresh must not undo it.
  void _applyUser(UserModel me) {
    final before = user.value;
    user.value = me;
    userName.value = me.displayName;
    userEmail.value = me.email;
    avatarUrl.value = me.avatarUrl;
    notificationsEnabled.value = me.notificationsEnabled;
    selectedContinent.value = me.regionName;
    _refill(profileNameController, before?.fullName, me.fullName);
    _refill(profileAddressController, before?.address, me.address);
    final known = before?.children.map((c) => c.name).toList() ?? const [];
    if (listEquals(_typedChildNames, known)) {
      _setChildFields(me.children.map((c) => c.name).toList());
    }
  }

  void _refill(TextEditingController field, String? before, String now) {
    if (field.text.trim() == (before ?? '').trim()) field.text = now;
  }

  /// Called when the Profile screen opens so it shows the saved values.
  void prepareProfileForm() {
    final me = user.value;
    if (me == null) return;
    profileNameController.text = me.fullName;
    profileAddressController.text = me.address;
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
    isUploadingAvatar.value = true;
    try {
      _applyUser(await _api.uploadAvatar(File(file.path)));
      CustomSnackBar.success(MoreStrings.get('profile_photo_updated'));
    } catch (_) {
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
      _reloadBackgrounds();
      Get.back();
      CustomSnackBar.success(
        MoreStrings.get('region_updated', {'region': region.displayName}),
      );
    } catch (_) {
    } finally {
      isSaving.value = false;
    }
  }

  /// Every day's background, past memories included, follows the region.
  void _reloadBackgrounds() {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().loadHome();
    }
    if (Get.isRegistered<MemoriesController>()) {
      Get.find<MemoriesController>().loadMonth();
    }
    if (Get.isRegistered<FavoriteController>()) {
      Get.find<FavoriteController>().loadFavorites();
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

  /// Called when the Children page opens so it shows the saved names, not ones
  /// typed earlier and never saved.
  void prepareChildrenForm() {
    final me = user.value;
    if (me != null) _setChildFields(me.children.map((c) => c.name).toList());
  }

  List<String> get _typedChildNames => childControllers
      .map((c) => c.text.trim())
      .where((name) => name.isNotEmpty)
      .toList();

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
    final names = _typedChildNames;
    isSaving.value = true;
    try {
      final children = await _api.saveChildren(names);
      user.value = user.value?.copyWith(children: children);
      Get.back();
      CustomSnackBar.success(MoreStrings.get('children_saved'));
    } catch (_) {
    } finally {
      isSaving.value = false;
    }
  }

  // ── Password & account ──────────────────────────────────────────────────

  /// Called when the Change Password page opens: nothing typed earlier may
  /// still be there.
  void preparePasswordForm() {
    for (final field in [
      oldPasswordController,
      newPasswordController,
      confirmPasswordController,
    ]) {
      field.clear();
    }
    for (final hidden in [
      obscureOldPassword,
      obscureNewPassword,
      obscureConfirmPassword,
    ]) {
      hidden.value = true;
    }
  }

  Future<void> saveChangedPassword() async {
    if (isSaving.value) return;
    if (oldPasswordController.text.isEmpty) {
      CustomSnackBar.warning(MoreStrings.get('password_enter_current'));
      return;
    }
    if (newPasswordController.text.length < 8 ||
        newPasswordController.text != confirmPasswordController.text) {
      CustomSnackBar.warning(MoreStrings.get('password_mismatch'));
      return;
    }
    isSaving.value = true;
    try {
      final session = await _api.changePassword(
        oldPassword: oldPasswordController.text,
        newPassword: newPasswordController.text,
      );
      // The server signs out every device; this keeps this one signed in.
      if (session != null) {
        await StorageService.saveToken(session.access);
        await StorageService.saveRefreshToken(session.refresh);
      }
      preparePasswordForm();
      Get.back();
      CustomSnackBar.success(MoreStrings.get('password_changed'));
    } catch (_) {
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> confirmDeleteAccount() async {
    final deleted = await Get.dialog<bool>(
      DeleteAccountDialog(onDelete: _api.deleteAccount),
    );
    if (deleted != true) return;
    NoteDrafts.clear();
    await _signOut();
    CustomSnackBar.success(MoreStrings.get('delete_done'));
  }

  Future<void> logOut() async {
    // Notes that could not be sent yet wait for this account on this phone.
    final unsent = NoteDrafts.all().isNotEmpty;
    final confirmed = await AppDialog.confirm(
      title: MoreStrings.get('log_out_title'),
      message: MoreStrings.get(unsent ? 'log_out_unsent' : 'log_out_body'),
      confirmLabel: MoreStrings.get('more_log_out'),
      cancelLabel: CommonStrings.get('cancel'),
    );
    if (confirmed) await _signOut();
  }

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

  /// "Mia, Leo" for the Profile page; '' when no child was added.
  String get childNames =>
      (user.value?.children ?? const []).map((c) => c.name).join(', ');

  // ── Plans ───────────────────────────────────────────────────────────────

  /// "Free plan" / "Plan gratis"
  String get planLabel => MoreStrings.get('more_plan', {
    'plan': Get.find<LanguageController>().isSpanish
        ? currentPlan.localizedName.toLowerCase()
        : currentPlan.localizedName,
  });

  String get currentPlanSubtitle {
    final plan = user.value?.plan;
    if (plan == null || plan.isFree) {
      return MoreStrings.get('sub_basic_features');
    }
    // Nobody is billed in the test phase.
    if (plan.interval == null || planTesting) {
      return MoreStrings.get('sub_active');
    }
    final interval = switch (plan.interval) {
      'month' => MoreStrings.get('sub_interval_month'),
      'year' => MoreStrings.get('sub_interval_year'),
      final other => other!,
    };
    return MoreStrings.get('sub_billed_every', {'interval': interval});
  }

  /// What can be chosen, smallest first: the app's own list, with the server's
  /// prices and limits once they are known.
  final RxList<PlanModel> plans = PlanModel.tiers.obs;

  Future<void> loadPlans() async {
    try {
      final known = {for (final plan in await _api.fetchPlans()) plan.id: plan};
      plans.assignAll([
        for (final plan in PlanModel.tiers) known[plan.id] ?? plan,
      ]);
    } catch (_) {
      // The ones already shown stay.
    }
  }

  static const recommendedPlan = 'Premium';

  final RxString _selectedPlan = recommendedPlan.obs;

  /// The plan tapped on the Subscription page.
  PlanModel get selectedPlan =>
      plans.firstWhere((plan) => plan.id == _selectedPlan.value);

  void selectPlan(PlanModel plan) => _selectedPlan.value = plan.id;

  bool isCurrentPlan(PlanModel plan) => currentPlan.id == plan.id;

  /// The smallest plan with room for more files of [kind] a day; null when the
  /// user has the most already.
  PlanModel? planWithMore(String kind) => plans.firstWhereOrNull(
    (plan) => plan.maxPerDay(kind) > currentPlan.maxPerDay(kind),
  );

  /// Opens the Subscription page. For someone who needs more files of [kind],
  /// the plan that allows them is selected already.
  void openSubscription({String? moreOf}) {
    final better = moreOf == null ? null : planWithMore(moreOf);
    _selectedPlan.value = better?.id ?? recommendedPlan;
    loadPlans();
    Get.toNamed(AppRoutes.subscriptionPricing);
  }

  /// Test phase: the server lets people switch plans without paying.
  bool get planTesting => user.value?.planTesting ?? false;

  /// Moves the user to [selectedPlan]. Outside the test phase this is where the
  /// purchase starts, once the stores know the plans.
  Future<void> changePlan() async {
    if (isSaving.value) return;
    if (user.value?.planTesting == false) {
      CustomSnackBar.info(MoreStrings.get('sub_not_available'));
      return;
    }
    isSaving.value = true;
    try {
      _applyUser(await _api.changePlan(selectedPlan.id));
      CustomSnackBar.success(
        MoreStrings.get('sub_switched', {'plan': currentPlan.localizedName}),
      );
    } catch (_) {
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    _languageWorker?.dispose();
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
