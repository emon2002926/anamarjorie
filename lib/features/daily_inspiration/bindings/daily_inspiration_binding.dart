import 'package:get/get.dart';

import '../controllers/daily_inspiration_controller.dart';

class DailyInspirationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DailyInspirationController>(DailyInspirationController.new);
  }
}
