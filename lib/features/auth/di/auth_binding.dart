import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

class AuthBinding {
  AuthBinding._();

  static void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
  }
}
