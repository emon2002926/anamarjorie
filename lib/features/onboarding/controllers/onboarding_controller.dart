import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/language_controller.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../routes/app_routes.dart';
import '../data/onboarding_api.dart';
import '../models/onboarding_draft.dart';
import '../models/region_model.dart';

/// Manages the onboarding screens.
///
/// * First launch: a single Welcome screen, then Sign In.
/// * Tapping Sign Up on the Sign In screen opens a two-step setup (continent,
///   then child names) before the Sign Up form. On finish, the choices go to
///   [OnboardingDraft] and sign-up sends them with the new account.
class OnboardingController extends GetxController {
  OnboardingController({OnboardingApi? api})
    : _api = api ?? OnboardingApi(Get.find<ApiServices>());

  final OnboardingApi _api;

  PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  final RxList<RegionModel> continents = <RegionModel>[].obs;
  final RxBool isLoadingRegions = false.obs;
  final RxBool regionsFailed = false.obs;

  /// Name of the selected region ('' until the user picks one).
  final RxString selectedContinent = ''.obs;

  final RxList<TextEditingController> childNameControllers =
      <TextEditingController>[TextEditingController()].obs;

  @override
  void onInit() {
    super.onInit();
    loadRegions();
    // Region names come in the app's language.
    _languageWorker = ever<String>(
      Get.find<LanguageController>().code,
      (_) => loadRegions(),
    );
  }

  Worker? _languageWorker;

  Future<void> loadRegions() async {
    isLoadingRegions.value = true;
    regionsFailed.value = false;
    try {
      final regions = await _api.fetchRegions();
      continents.assignAll(regions);
      if (selectedContinent.value.isEmpty && regions.isNotEmpty) {
        selectedContinent.value = regions.first.name;
      }
    } catch (_) {
      regionsFailed.value = true;
    } finally {
      isLoadingRegions.value = false;
    }
  }

  /// Id of the selected region, or null when regions could not be loaded.
  int? get selectedRegionId =>
      continents.firstWhereOrNull((r) => r.name == selectedContinent.value)?.id;

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void selectContinent(String continent) {
    selectedContinent.value = continent;
  }

  void addChildField() {
    childNameControllers.add(TextEditingController());
  }

  void removeChildField(int index) {
    if (childNameControllers.length <= 1) return;
    final controller = childNameControllers.removeAt(index);
    controller.dispose();
  }

  List<String> get childNames => childNameControllers
      .map((c) => c.text.trim())
      .where((name) => name.isNotEmpty)
      .toList();

  /// Starts the Sign Up journey: continent step, child-name step, then the
  /// Sign Up form. Safe to call from anywhere.
  static void startSignUp() {
    Get.find<OnboardingController>().resetSetup();
    Get.toNamed(AppRoutes.signUpSetup);
  }

  /// Back to the first setup step (a fresh PageController so the new page view
  /// does not open on the previous visit's page).
  void resetSetup() {
    pageController.dispose();
    pageController = PageController();
    currentPage.value = 0;
  }

  /// Welcome screen's GET STARTED.
  void finishWelcome() => Get.offAllNamed(AppRoutes.signIn);

  /// Back inside the setup: previous step, or leave when on the first one.
  /// Returns true when it moved a step (so the caller keeps the route).
  bool previousStep() {
    if (currentPage.value == 0) return false;
    pageController.previousPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
    return true;
  }

  void nextPage() {
    if (currentPage.value < 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      completeOnboarding();
    }
  }

  void completeOnboarding() {
    OnboardingDraft.regionId = selectedRegionId;
    OnboardingDraft.childNames = childNames;
    Get.toNamed(AppRoutes.signUp);
  }

  @override
  void onClose() {
    _languageWorker?.dispose();
    pageController.dispose();
    for (final controller in childNameControllers) {
      controller.dispose();
    }
    super.onClose();
  }
}
