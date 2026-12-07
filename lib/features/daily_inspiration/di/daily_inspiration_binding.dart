import 'package:get/get.dart';

import '../controllers/daily_inspiration_controller.dart';

class DailyInspirationBinding {
  DailyInspirationBinding._();

  static void dependencies() {
    Get.lazyPut<DailyInspirationController>(
      () => DailyInspirationController(),
      fenix: true,
    );
  }
}
