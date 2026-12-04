import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../memories/controllers/memories_controller.dart';

/// Represents a memory card entry displayed on the Home screen.
class HomeMemoryItem {
  const HomeMemoryItem({
    required this.imageAsset,
    required this.date,
  });

  final String imageAsset;
  final String date;
}

/// Manages state and navigation for the Home screen.
class HomeController extends GetxController {
  final RxInt currentTab = 0.obs;
  final RxString userName = 'Alex hawkin'.obs;

  final List<HomeMemoryItem> memories = const [
    HomeMemoryItem(
      imageAsset: 'assets/memoris1.png',
      date: '16 December, 2022',
    ),
    HomeMemoryItem(
      imageAsset: 'assets/memoris2.png',
      date: '16 December, 2022',
    ),
    HomeMemoryItem(
      imageAsset: 'assets/memoris3.png',
      date: '16 December, 2022',
    ),
    HomeMemoryItem(
      imageAsset: 'assets/memoris4.png',
      date: '16 December, 2022',
    ),
  ];

  void openDailyInspiration() {
    Get.toNamed(AppRoutes.dailyInspiration);
  }

  void selectTab(int index) {
    currentTab.value = index;
    if (index == 2) {
      Get.toNamed(AppRoutes.memories);
    }
  }

  void onCreateMemory() {
    Get.find<MemoriesController>().openMemoryDetail();
  }

  void openMemory(int index) {
    final memoriesCtrl = Get.find<MemoriesController>();
    memoriesCtrl.openMemoryDetail(entry: memoriesCtrl.memories[index]);
  }
}
