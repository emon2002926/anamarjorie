import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';

/// Represents a selectable continent option in the onboarding flow.
class ContinentOption {
  const ContinentOption({
    required this.name,
    this.imageAsset,
  });

  final String name;

  /// Optional asset path for the continent illustration (e.g., 'assets/asia.png').
  /// When null, a clean placeholder icon is displayed.
  final String? imageAsset;
}

/// Manages state and navigation for the multi-step onboarding flow.
class OnboardingController extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  final List<ContinentOption> continents = const [
    ContinentOption(name: 'Europe', imageAsset: 'assets/eurupe.png'),
    ContinentOption(name: 'Asia', imageAsset: 'assets/asia.png'),
    ContinentOption(name: 'Africa', imageAsset: 'assets/africa.png'),
    ContinentOption(name: 'America', imageAsset: 'assets/america.png'),
  ];

  final RxString selectedContinent = 'Asia'.obs;

  final RxList<TextEditingController> childNameControllers =
      <TextEditingController>[TextEditingController()].obs;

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
