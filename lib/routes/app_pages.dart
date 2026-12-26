import 'package:get/get.dart';

import '../core/util/storage_service.dart';

import '../features/auth/views/forgot_password_view.dart';
import '../features/auth/views/otp_view.dart';
import '../features/auth/views/reset_password_view.dart';
import '../features/auth/views/sign_in_view.dart';
import '../features/auth/views/sign_up_view.dart';
import '../features/auth/views/subscription_view.dart';
import '../features/base_screen/views/base_screen_view.dart';
import '../features/children/views/child_info_view.dart';
import '../features/children/views/children_view.dart';
import '../features/daily_inspiration/views/daily_inspiration_view.dart';
import '../features/memories/views/memories_view.dart';
import '../features/memories/views/memory_detail_view.dart';
import '../features/more/views/change_password_view.dart';
import '../features/more/views/faqs_view.dart';
import '../features/more/views/legal_info_view.dart';
import '../features/more/views/profile_update_view.dart';
import '../features/more/views/select_continental_view.dart';
import '../features/more/views/subscription_pricing_view.dart';
import '../features/onboarding/views/onboarding_view.dart';
import '../features/onboarding/views/sign_up_setup_view.dart';
import 'app_routes.dart';

/// Named GetX pages. Controllers come from [AppBindings.init], not per page.
abstract final class AppPages {
  /// Signed-in users go straight to Home.
  static String get initial =>
      StorageService.hasToken ? AppRoutes.home : AppRoutes.onboarding;

  static final List<GetPage<dynamic>> pages = [
    GetPage(name: AppRoutes.onboarding, page: () => const OnboardingView()),
    GetPage(name: AppRoutes.signIn, page: () => const SignInView()),
    GetPage(name: AppRoutes.signUpSetup, page: () => const SignUpSetupView()),
    GetPage(name: AppRoutes.signUp, page: () => const SignUpView()),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
    ),
    GetPage(name: AppRoutes.otp, page: () => const OtpView()),
    GetPage(
      name: AppRoutes.resetPassword,
      page: () => const ResetPasswordView(),
    ),
    GetPage(name: AppRoutes.subscription, page: () => const SubscriptionView()),
    GetPage(name: AppRoutes.home, page: () => const BaseScreenView()),
    GetPage(
      name: AppRoutes.dailyInspiration,
      page: () => const DailyInspirationView(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
      // Home stays where it is under the page that fades in.
      showCupertinoParallax: false,
    ),
    GetPage(name: AppRoutes.memories, page: () => const MemoriesView()),
    GetPage(name: AppRoutes.memoryDetail, page: () => const MemoryDetailView()),
    GetPage(
      name: AppRoutes.profileUpdate,
      page: () => const ProfileUpdateView(),
    ),
    GetPage(name: AppRoutes.yourChildren, page: () => const ChildrenView()),
    GetPage(name: AppRoutes.childInfo, page: () => const ChildInfoView()),
    GetPage(
      name: AppRoutes.changePassword,
      page: () => const ChangePasswordView(),
    ),
    GetPage(
      name: AppRoutes.selectContinental,
      page: () => const SelectContinentalView(),
    ),
    GetPage(
      name: AppRoutes.subscriptionPricing,
      page: () => const SubscriptionPricingView(),
    ),
    GetPage(name: AppRoutes.aboutUs, page: () => const AboutUsView()),
    GetPage(
      name: AppRoutes.termsConditions,
      page: () => const TermsConditionsView(),
    ),
    GetPage(
      name: AppRoutes.privacyPolicy,
      page: () => const PrivacyPolicyView(),
    ),
    GetPage(name: AppRoutes.faqs, page: () => const FaqsView()),
  ];
}
