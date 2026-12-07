import 'package:get/get.dart';

import '../controllers/base_screen_controller.dart';

class BaseScreenBinding {
  BaseScreenBinding._();

  static void dependencies() {
    Get.lazyPut<BaseScreenController>(
      () => BaseScreenController(),
      fenix: true,
    );
  }
}
