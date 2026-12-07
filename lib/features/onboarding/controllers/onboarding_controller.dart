import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/api/services/api_services.dart';
import '../../../routes/app_routes.dart';
import '../data/onboarding_api.dart';
import '../models/onboarding_draft.dart';
import '../models/region_model.dart';

/// Manages state and navigation for the multi-step onboarding flow.
///
/// On finish, the chosen region and child names go to [OnboardingDraft];
/// sign-up sends them with the new account.
class OnboardingController extends GetxController {
  OnboardingController({OnboardingApi? api})
      : _api = api ?? OnboardingApi(Get.find<ApiServices>());

  final OnboardingApi _api;

  final PageController pageController = PageController();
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
  }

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

  void nextPage() {
    if (currentPage.value < 2) {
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
    Get.offAllNamed(AppRoutes.signIn);
  }

  @override
  void onClose() {
    pageController.dispose();
    for (final controller in childNameControllers) {
      controller.dispose();
    }
    super.onClose();
  }
}
