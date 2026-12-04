import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:anamarjorie/core/routes/app_routes.dart';
import 'package:anamarjorie/core/widgets/app_primary_button.dart';
import 'package:anamarjorie/features/onboarding/controllers/onboarding_controller.dart';
import 'package:anamarjorie/main.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets('Onboarding, auth, home, and daily inspiration flows work', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());

    // Step 1: Welcome screen
    expect(find.text('GET STARTED'), findsOneWidget);
    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();

    // Step 2: Select Your Continent
    expect(find.text('Select Your Continent'), findsOneWidget);
    await tester.tap(find.text('Europe'));
    await tester.pump();
    expect(Get.find<OnboardingController>().selectedContinent.value, 'Europe');

    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();

    // Step 3: Child's Name -> Sign In
    expect(find.text('Enter Your Child’s Name'), findsOneWidget);
    await tester.tap(find.text('+ Add Child'));
    await tester.pump();
    expect(find.byType(TextField), findsNWidgets(2));

    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();

    // Sign In screen -> Forgot Password -> OTP -> Reset Password
    expect(find.text('Sign In'), findsOneWidget);
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.text('Forget Password'), findsOneWidget);

    Get.toNamed(AppRoutes.otp);
    await tester.pumpAndSettle();
    expect(find.text('Enter Your OTP'), findsOneWidget);

    Get.toNamed(AppRoutes.resetPassword);
    await tester.pumpAndSettle();
    expect(find.text('Reset Your Password'), findsOneWidget);

    // Sign Up -> Subscription
    Get.toNamed(AppRoutes.signUp);
    await tester.pumpAndSettle();
    expect(find.text('Create Your Legacy'), findsOneWidget);

    Get.toNamed(AppRoutes.subscription);
    await tester.pumpAndSettle();
    expect(find.text('Silver'), findsOneWidget);
    expect(find.text('Gold'), findsOneWidget);
    expect(find.text('Platinum'), findsOneWidget);

    // Back to Sign In -> Login -> Home -> Daily Inspiration -> MORE INSPIRATION -> SKIP
    Get.offAllNamed(AppRoutes.signIn);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    expect(find.text('Daily Inspiration'), findsOneWidget);
    expect(find.text('My Memories'), findsOneWidget);

    await tester.tap(find.text('Daily Inspiration'));
    await tester.pumpAndSettle();
    expect(find.text('SKIP'), findsOneWidget);
    expect(find.text('MORE INSPIRATION'), findsOneWidget);

    await tester.tap(find.text('MORE INSPIRATION'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('SKIP'));
    await tester.pumpAndSettle();
    expect(find.text('My Memories'), findsOneWidget);

    // Tap '+' to open new MemoryDetailView
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('SKIP'), findsOneWidget);
    expect(find.text('SAVE'), findsOneWidget);
    expect(find.text('Type Here...'), findsOneWidget);

    await tester.tap(find.text('SKIP'));
    await tester.pumpAndSettle();
    expect(find.text('My Memories'), findsOneWidget);

    // Switch to Memories tab -> persistent bottom nav bar stays visible
    await tester.tap(find.text('Memories').last);
    await tester.pumpAndSettle();
    expect(find.text('Memories'), findsNWidgets(2));
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Favorite'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    // Switch to Favorite tab -> open favorite detail -> CLOSE
    await tester.tap(find.text('Favorite'));
    await tester.pumpAndSettle();
    expect(find.text('Favorite'), findsNWidgets(2));

    await tester.tap(find.text('Every day is a new\nopportunity to......').first);
    await tester.pumpAndSettle();
    expect(find.text('CLOSE'), findsOneWidget);
    expect(find.text('MORE INSPIRATION'), findsOneWidget);

    await tester.tap(find.text('CLOSE'));
    await tester.pumpAndSettle();
    expect(find.text('Favorite'), findsNWidgets(2));

    // Switch to More tab -> verify sections and sub-pages
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Personal Details'), findsOneWidget);
    expect(find.text('Log Out'), findsOneWidget);

    await tester.tap(find.text('Personal Details'));
    await tester.pumpAndSettle();
    expect(find.text('Profile Update'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();

    Get.toNamed(AppRoutes.faqs);
    await tester.pumpAndSettle();
    expect(find.text("FAQ's"), findsOneWidget);
    await tester.tap(find.text("What is Mom's Diary?"));
    await tester.pump();

    Get.toNamed(AppRoutes.subscriptionPricing);
    await tester.pumpAndSettle();
    expect(find.text('Subscription & Pricing'), findsOneWidget);
  });
}
