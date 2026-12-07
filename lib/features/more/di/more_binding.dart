import 'package:get/get.dart';

import '../controllers/more_controller.dart';

class MoreBinding {
  MoreBinding._();

  static void dependencies() {
    Get.lazyPut<MoreController>(() => MoreController(), fenix: true);
  }
}
