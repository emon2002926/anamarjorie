import 'package:get/get.dart';

import '../controllers/memories_controller.dart';

class MemoriesBinding {
  MemoriesBinding._();

  static void dependencies() {
    Get.lazyPut<MemoriesController>(() => MemoriesController(), fenix: true);
  }
}
