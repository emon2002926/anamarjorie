import 'package:get/get.dart';

import '../../memories/controllers/memories_controller.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(HomeController.new);
    Get.lazyPut<MemoriesController>(MemoriesController.new, fenix: true);
  }
}
