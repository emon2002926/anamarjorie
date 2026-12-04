import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';

/// Represents a memory item in the Memories grid.
class MemoryEntry {
  const MemoryEntry({
    required this.imageAsset,
    required this.date,
    required this.note,
  });

  final String imageAsset;
  final String date;
  final String note;
}

/// Manages Memories list and Memory Detail/Editor state.
class MemoriesController extends GetxController {
  final List<MemoryEntry> memories = const [
    MemoryEntry(
      imageAsset: 'assets/memoris1.png',
      date: '16 December, 2022',
      note: _sampleLetter,
    ),
    MemoryEntry(
      imageAsset: 'assets/memoris2.png',
      date: '16 December, 2022',
      note: _sampleLetter,
    ),
    MemoryEntry(
      imageAsset: 'assets/memoris3.png',
      date: '16 December, 2022',
      note: _sampleLetter,
    ),
    MemoryEntry(
      imageAsset: 'assets/memoris4.png',
      date: '16 December, 2022',
      note: _sampleLetter,
    ),
    MemoryEntry(
      imageAsset: 'assets/memoris1.png',
      date: '16 December, 2022',
      note: _sampleLetter,
    ),
    MemoryEntry(
      imageAsset: 'assets/memoris2.png',
      date: '16 December, 2022',
      note: _sampleLetter,
    ),
  ];

  static const String _sampleLetter =
      'My dear child,\n\n'
      'No matter how old you grow, you will always be my little one. '
      'I may not always say it, but every little thing about you matters to me. '
      'When you are happy, my heart feels happy. When life gets difficult, '
      'I wish I could take away every worry and make things easier for you.\n\n'
      'With all my love,\nMom ❤️';

  final TextEditingController noteController = TextEditingController();
  final FocusNode noteFocusNode = FocusNode();
  final RxBool showMediaLayout = true.obs;
  final RxBool isNewMemory = false.obs;

  void openMemoryDetail({MemoryEntry? entry}) {
    if (entry == null) {
      isNewMemory.value = true;
      noteController.clear();
      showMediaLayout.value = false;
    } else {
      isNewMemory.value = false;
      noteController.text = entry.note;
      showMediaLayout.value = true;
    }
    Get.toNamed(AppRoutes.memoryDetail);
  }

  void toggleMediaLayout() {
    showMediaLayout.value = !showMediaLayout.value;
  }

  void focusNoteEditor() {
    noteFocusNode.requestFocus();
  }

  void skip() {
    Get.back();
  }

  void saveMemory() {
    Get.back();
    Get.snackbar(
      'Memory Saved',
      'Your precious memory has been saved.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      backgroundColor: AppColors.textPrimary,
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    noteController.dispose();
    noteFocusNode.dispose();
    super.onClose();
  }
}
