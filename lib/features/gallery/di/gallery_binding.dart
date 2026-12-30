import 'package:get/get.dart';

import '../controllers/gallery_controller.dart';

class GalleryBinding {
  GalleryBinding._();

  static void dependencies() {
    Get.lazyPut<GalleryController>(() => GalleryController(), fenix: true);
  }
}
