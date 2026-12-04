import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/routes/app_routes.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/bindings/auth_binding.dart';
import 'features/auth/views/forgot_password_view.dart';
import 'features/auth/views/otp_view.dart';
import 'features/auth/views/reset_password_view.dart';
import 'features/auth/views/sign_in_view.dart';
import 'features/auth/views/sign_up_view.dart';
import 'features/auth/views/subscription_view.dart';
import 'features/base_screen/bindings/base_screen_binding.dart';
import 'features/base_screen/views/base_screen_view.dart';
import 'features/daily_inspiration/bindings/daily_inspiration_binding.dart';
import 'features/daily_inspiration/views/daily_inspiration_view.dart';
import 'features/memories/bindings/memories_binding.dart';
import 'features/memories/views/memories_view.dart';
import 'features/memories/views/memory_detail_view.dart';
import 'features/more/bindings/more_binding.dart';
import 'features/more/views/change_password_view.dart';
import 'features/more/views/faqs_view.dart';
import 'features/more/views/legal_info_view.dart';
import 'features/more/views/profile_update_view.dart';
import 'features/more/views/select_continental_view.dart';
import 'features/more/views/subscription_pricing_view.dart';
import 'features/more/views/your_children_view.dart';
import 'features/onboarding/bindings/onboarding_binding.dart';
import 'features/onboarding/views/onboarding_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Diario de Mama',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
        ),
      ),
      initialRoute: AppRoutes.onboarding,
      getPages: [
        GetPage(
          name: AppRoutes.onboarding,
          page: OnboardingView.new,
          binding: OnboardingBinding(),
        ),
        GetPage(
          name: AppRoutes.signIn,
          page: SignInView.new,
          binding: AuthBinding(),
        ),
        GetPage(
          name: AppRoutes.signUp,
          page: SignUpView.new,
          binding: AuthBinding(),
        ),
        GetPage(
          name: AppRoutes.forgotPassword,
          page: ForgotPasswordView.new,
          binding: AuthBinding(),
        ),
        GetPage(
          name: AppRoutes.otp,
          page: OtpView.new,
          binding: AuthBinding(),
        ),
        GetPage(
          name: AppRoutes.resetPassword,
          page: ResetPasswordView.new,
          binding: AuthBinding(),
        ),
        GetPage(
          name: AppRoutes.subscription,
          page: SubscriptionView.new,
          binding: AuthBinding(),
        ),
        GetPage(
          name: AppRoutes.home,
          page: BaseScreenView.new,
          binding: BaseScreenBinding(),
        ),
        GetPage(
          name: AppRoutes.dailyInspiration,
          page: DailyInspirationView.new,
          binding: DailyInspirationBinding(),
        ),
        GetPage(
          name: AppRoutes.memories,
          page: MemoriesView.new,
          binding: MemoriesBinding(),
        ),
        GetPage(
          name: AppRoutes.memoryDetail,
          page: MemoryDetailView.new,
          binding: MemoriesBinding(),
        ),
        GetPage(
          name: AppRoutes.profileUpdate,
          page: ProfileUpdateView.new,
          binding: MoreBinding(),
        ),
        GetPage(
          name: AppRoutes.yourChildren,
          page: YourChildrenView.new,
          binding: MoreBinding(),
        ),
        GetPage(
          name: AppRoutes.changePassword,
          page: ChangePasswordView.new,
          binding: MoreBinding(),
        ),
        GetPage(
          name: AppRoutes.selectContinental,
          page: SelectContinentalView.new,
          binding: MoreBinding(),
        ),
        GetPage(
          name: AppRoutes.subscriptionPricing,
          page: SubscriptionPricingView.new,
          binding: MoreBinding(),
        ),
        GetPage(
          name: AppRoutes.aboutUs,
          page: AboutUsView.new,
          binding: MoreBinding(),
        ),
        GetPage(
          name: AppRoutes.termsConditions,
          page: TermsConditionsView.new,
          binding: MoreBinding(),
        ),
        GetPage(
          name: AppRoutes.privacyPolicy,
          page: PrivacyPolicyView.new,
          binding: MoreBinding(),
        ),
        GetPage(
          name: AppRoutes.faqs,
          page: FaqsView.new,
          binding: MoreBinding(),
        ),
      ],
    );
  }
}
