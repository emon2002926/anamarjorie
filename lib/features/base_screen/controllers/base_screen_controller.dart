import 'package:get/get.dart';

import '../../memories/controllers/memories_controller.dart';

/// Manages the active tab index for the persistent bottom navigation shell.
class BaseScreenController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void selectTab(int index) {
    currentIndex.value = index;
  }

  void openCreateMemory() {
    Get.find<MemoriesController>().openMemoryDetail();
  }
}
