import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Model representing a single Daily Inspiration page.
class DailyInspirationItem {
  DailyInspirationItem({
    required this.backgroundAsset,
    required this.quote,
    bool initialLiked = true,
  }) : isLiked = initialLiked.obs;

  final String backgroundAsset;
  final String quote;
  final RxBool isLiked;
}

/// Manages Daily Inspiration pages, favorite state, and navigation.
class DailyInspirationController extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentIndex = 0.obs;

  late final String closeLabel;
  late final List<DailyInspirationItem> items;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    closeLabel = (args?['closeLabel'] as String?) ?? 'SKIP';
    final initialBackground = args?['initialBackground'] as String?;

    items = [
      DailyInspirationItem(
        backgroundAsset: initialBackground ?? 'assets/Daily1.png',
        quote:
            'Every day is a new\nopportunity to choose\nkindness toward yourself.',
      ),
      DailyInspirationItem(
        backgroundAsset: 'assets/Daily2.png',
        quote:
            'Every day is a new\nopportunity to choose\nkindness toward yourself.',
      ),
    ];
  }

  void onPageChanged(int index) {
    currentIndex.value = index;
  }

  void toggleLike(int index) {
    items[index].isLiked.value = !items[index].isLiked.value;
  }

  void moreInspiration() {
    final nextIndex = (currentIndex.value + 1) % items.length;
    pageController.animateToPage(
      nextIndex,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void skip() {
    Get.back();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
