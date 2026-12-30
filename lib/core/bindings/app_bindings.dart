import 'package:get/get.dart';

import '../constants/language_controller.dart';
import '../../features/auth/di/auth_binding.dart';
import '../../features/base_screen/di/base_screen_binding.dart';
import '../../features/children/di/children_binding.dart';
import '../../features/daily_inspiration/di/daily_inspiration_binding.dart';
import '../../features/favorite/di/favorite_binding.dart';
import '../../features/gallery/di/gallery_binding.dart';
import '../../features/home/di/home_binding.dart';
import '../../features/memories/di/memories_binding.dart';
import '../../features/more/di/more_binding.dart';
import '../../features/onboarding/di/onboarding_binding.dart';

/// Registers app-wide dependencies and every feature's binding.
class AppBindings {
  AppBindings._();

  static void init() {
    Get.put<LanguageController>(LanguageController(), permanent: true);

    OnboardingBinding.dependencies();
    AuthBinding.dependencies();
    BaseScreenBinding.dependencies();
    HomeBinding.dependencies();
    FavoriteBinding.dependencies();
    GalleryBinding.dependencies();
    MemoriesBinding.dependencies();
    MoreBinding.dependencies();
    ChildrenBinding.dependencies();
    DailyInspirationBinding.dependencies();
  }
}
