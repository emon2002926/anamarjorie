import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';

/// FAQ accordion item model.
class FaqItem {
  FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;
  final RxBool isExpanded = false.obs;
}

/// Manages profile, account settings, preferences, and legal/FAQ state.
class MoreController extends GetxController {
  // User profile
  final RxString userName = 'Alex Hawkin'.obs;
  final RxString userEmail = 'alexhawkin@email.com'.obs;
  final RxString currentPlanName = 'Gold'.obs;
  final RxString currentPlanPrice = '\$49.99'.obs;
  final RxString selectedImageName = ''.obs;

  // Profile Update
  final TextEditingController profileNameController =
      TextEditingController(text: 'Alex Hawkin');
  final TextEditingController profileAddressController = TextEditingController();

  // Your Children
  final RxList<TextEditingController> childControllers =
      <TextEditingController>[
        TextEditingController(text: "Eleanor's Journal"),
      ].obs;

  // Change Password
  final TextEditingController oldPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final RxBool obscureOldPassword = true.obs;
  final RxBool obscureNewPassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;

  // Continent
  final List<({String name, String asset})> continents = const [
    (name: 'Europe', asset: 'assets/eurupe.png'),
    (name: 'Asia', asset: 'assets/asia.png'),
    (name: 'Africa', asset: 'assets/africa.png'),
    (name: 'America', asset: 'assets/america.png'),
  ];
  final RxString selectedContinent = 'Asia'.obs;

  // Preferences
  final RxBool notificationsEnabled = false.obs;

  // FAQs
  final List<FaqItem> faqs = [
    FaqItem(
      question: "What is Mom's Diary?",
      answer:
          "Mom's Diary is a personal space to preserve your motherhood journey through notes, photos, videos, and audio memories.",
    ),
    FaqItem(
      question: 'Can I add multiple child name?',
      answer:
          'Yes! You can add multiple children from the Your Children section and keep personalized journals for each one.',
    ),
    FaqItem(
      question: 'Can I upload photos and videos?',
      answer:
          'Yes, every memory entry supports photos, videos, audio recordings, and written notes.',
    ),
    FaqItem(
      question: 'What is Letters to the Future?',
      answer:
          'Letters to the Future lets you write heartfelt notes and milestone stories for your child to read as they grow.',
    ),
    FaqItem(
      question: 'How can I upgrade my subscription?',
      answer:
          'Tap your current plan badge in the More section to view and switch between Silver, Platinum, and Gold plans.',
    ),
  ];

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
  }

  void toggleFaq(int index) {
    faqs[index].isExpanded.value = !faqs[index].isExpanded.value;
  }

  void selectContinent(String continent) {
    selectedContinent.value = continent;
  }

  void saveContinent() {
    Get.back();
    _showSaved('Continent updated to ${selectedContinent.value}.');
  }

  void addChildField() {
    childControllers.add(TextEditingController());
  }

  void removeChildField(int index) {
    if (childControllers.length <= 1) return;
    final ctrl = childControllers.removeAt(index);
    ctrl.dispose();
  }

  void saveChildren() {
    Get.back();
    _showSaved('Children profiles saved.');
  }

  void saveProfile() {
    final name = profileNameController.text.trim();
    if (name.isNotEmpty) {
      userName.value = name;
    }
    Get.back();
    _showSaved('Profile updated successfully.');
  }

  void chooseProfileImage() {
    selectedImageName.value = 'profile_photo.jpg';
  }

  void saveChangedPassword() {
    if (newPasswordController.text.length < 6 ||
        newPasswordController.text != confirmPasswordController.text) {
      Get.snackbar(
        'Attention',
        'Please make sure your new passwords match (min 6 characters).',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return;
    }
    oldPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
    Get.back();
    _showSaved('Password changed successfully.');
  }

  void selectSubscriptionPlan(String title, String price) {
    currentPlanName.value = title;
    currentPlanPrice.value = price;
    _showSaved('Selected $title plan ($price).');
  }

  void confirmDeleteAccount() {
    Get.defaultDialog(
      title: 'Delete Account',
      titleStyle: const TextStyle(
        fontFamily: 'Georgia',
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      middleText:
          'Are you sure you want to delete your account? This action cannot be undone.',
      middleTextStyle: const TextStyle(
        fontFamily: 'Georgia',
        fontSize: 13.5,
        color: AppColors.textSecondary,
      ),
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: AppColors.error,
      cancelTextColor: AppColors.textPrimary,
      onConfirm: () {
        Get.back();
        Get.offAllNamed(AppRoutes.signIn);
      },
    );
  }

  void logOut() {
    Get.offAllNamed(AppRoutes.signIn);
  }

  void _showSaved(String message) {
    Get.snackbar(
      'Saved',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      backgroundColor: AppColors.textPrimary,
      colorText: Colors.white,
    );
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
