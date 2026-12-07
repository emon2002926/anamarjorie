import 'package:get/get.dart';

import '../controllers/home_controller.dart';

class HomeBinding {
  HomeBinding._();

  static void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
  }
}
