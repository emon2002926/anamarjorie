import 'package:get/get.dart';

import '../controllers/child_controller.dart';

class ChildrenBinding {
  ChildrenBinding._();

  static void dependencies() {
    Get.lazyPut<ChildController>(() => ChildController(), fenix: true);
  }
}
