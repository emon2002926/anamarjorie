import 'package:get/get.dart';

import '../../favorite/controllers/favorite_controller.dart';
import '../../gallery/controllers/gallery_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../more/controllers/more_controller.dart';

/// Manages the active tab index for the persistent bottom navigation shell.
class BaseScreenController extends GetxController {
  static const int homeTab = 0;
  static const int favoritesTab = 1;
  static const int galleryTab = 2;
  static const int profileTab = 3;

  final RxInt currentIndex = homeTab.obs;

  @override
  void onInit() {
    super.onInit();
    // No tab needs it, but it sends the notes that are still on this phone. And
    // it must not belong to the page of a child, which would close it.
    if (Get.isRegistered<MemoriesController>()) Get.find<MemoriesController>();
  }

  void selectTab(int index) {
    // Its filters follow hearts and notes, which change on other pages.
    if (index == galleryTab && currentIndex.value != index) {
      Get.find<GalleryController>().load();
    }
    currentIndex.value = index;
  }

  /// "Try again" while the saved pages are shown.
  void reloadAll() {
    Get.find<HomeController>().refreshHome();
    Get.find<FavoriteController>().loadFavorites();
    Get.find<GalleryController>().load();
    Get.find<MemoriesController>().loadMonth();
    Get.find<MoreController>().loadProfile();
  }
}
