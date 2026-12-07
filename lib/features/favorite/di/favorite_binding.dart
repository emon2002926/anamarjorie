import 'package:get/get.dart';

import '../controllers/favorite_controller.dart';

class FavoriteBinding {
  FavoriteBinding._();

  static void dependencies() {
    Get.lazyPut<FavoriteController>(() => FavoriteController(), fenix: true);
  }
}
