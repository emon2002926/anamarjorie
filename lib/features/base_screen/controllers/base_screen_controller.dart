import 'package:get/get.dart';

import '../../favorite/controllers/favorite_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../more/controllers/more_controller.dart';

/// Manages the active tab index for the persistent bottom navigation shell.
class BaseScreenController extends GetxController {
  static const int homeTab = 0;
  static const int favoritesTab = 1;
  static const int memoriesTab = 2;
  static const int profileTab = 3;

  final RxInt currentIndex = homeTab.obs;

  void selectTab(int index) {
    currentIndex.value = index;
  }

  void openCreateMemory() {
    Get.find<MemoriesController>().openMemoryDetail();
  }

  /// "Try again" while the saved pages are shown.
  void reloadAll() {
    Get.find<HomeController>().refreshHome();
    Get.find<FavoriteController>().loadFavorites();
    Get.find<MemoriesController>().loadMonth();
    Get.find<MoreController>().loadProfile();
  }
}
