import 'package:get/get.dart';

import '../controllers/subscription_controller.dart';

class SubscriptionBinding {
  SubscriptionBinding._();

  /// Permanent: the purchase stream must be listened to from app start so
  /// pending or interrupted transactions are never missed.
  static void dependencies() {
    Get.put<SubscriptionController>(SubscriptionController(), permanent: true);
  }
}
