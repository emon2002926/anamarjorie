import 'package:get/get.dart';

import '../../favorite/controllers/favorite_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../more/controllers/more_controller.dart';
import '../controllers/base_screen_controller.dart';

class BaseScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BaseScreenController>(BaseScreenController.new);
    Get.lazyPut<HomeController>(HomeController.new);
    Get.lazyPut<FavoriteController>(FavoriteController.new);
    Get.lazyPut<MemoriesController>(MemoriesController.new, fenix: true);
    Get.lazyPut<MoreController>(MoreController.new, fenix: true);
  }
}
