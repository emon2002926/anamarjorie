import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:anamarjorie/core/bindings/app_bindings.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/util/app_date.dart';
import 'package:anamarjorie/core/widgets/buttons/app_primary_button.dart';
import 'package:anamarjorie/core/widgets/buttons/app_round_button.dart';
import 'package:anamarjorie/features/auth/controllers/auth_controller.dart';
import 'package:anamarjorie/features/daily_inspiration/views/daily_inspiration_view.dart';
import 'package:anamarjorie/features/onboarding/controllers/onboarding_controller.dart';
import 'package:anamarjorie/features/onboarding/models/onboarding_draft.dart';
import 'package:anamarjorie/main.dart';
import 'package:anamarjorie/routes/app_routes.dart';
import 'package:anamarjorie/features/more/views/subscription_pricing_view.dart';

// ── Canned API (same envelope and shapes as the Django /api/v1) ────────────

final _today = AppDate.iso(AppDate.today());

const _quote = 'Every day is a new opportunity to grow, love and remember.';

final _regions = [
  for (final (i, name) in ['Europe', 'Asia', 'Africa', 'America'].indexed)
    {'id': i + 1, 'name': name, 'image_url': ''},
];

const _basicPlan = {
  'id': 'Basic',
  'name': 'Basic',
  'price': 0,
  'interval': null,
  'max_children': 1,
};

final _user = {
  'id': 1,
  'full_name': 'Test Mom',
  'email': 'mom@example.com',
  'address': '',
  'avatar_url': '',
  'region': {'id': 1, 'name': 'Europe'},
  'notifications_enabled': false,
  'plan': _basicPlan,
  'children': [
    {'id': 1, 'name': 'Eleanor'},
  ],
};

Map<String, dynamic> _day({bool favorite = false}) => {
  'date': _today,
  'quote': _quote,
  'background_url': '',
  'is_favorite': favorite,
  'entry': null,
};

Object? _route(String method, String path) {
  switch ((method, path)) {
    case ('GET', '/regions'):
      return _regions;
    case ('POST', '/auth/register/send-code'):
      return <String, dynamic>{};
    case ('POST', '/auth/register'):
      return {
        'access': 'test-access',
        'refresh': 'test-refresh',
        'user': _user,
      };
    case ('POST', '/auth/login'):
      return {
        'access': 'test-access',
        'refresh': 'test-refresh',
        'user': _user,
      };
    case ('GET', '/me'):
      return _user;
    case ('GET', '/home'):
      return {
        'feature_card': {
          'title': 'Daily Inspiration',
          'daily_inspiration': _quote,
          'date': _today,
        },
        'memories': <Object>[],
      };
    case ('GET', '/inspirations'):
      return [_day()];
    case ('GET', '/favorites'):
      return [_day(favorite: true)];
    case ('GET', '/entries'):
      return <Object>[];
    case ('GET', '/faqs'):
      return [
        {'question': "What is Mom's Diary?", 'answer': 'A private diary.'},
      ];
  }
  if (method == 'GET' && path.startsWith('/days/')) return _day();
  return null;
}

final _client = MockClient((request) async {
  final path = request.url.path.replaceFirst('/api/v1', '');
  final data = _route(request.method, path);
  if (data == null) {
    return http.Response(
      jsonEncode({'success': false, 'message': 'Not found: $path'}),
      404,
    );
  }
  return http.Response(
    jsonEncode({'success': true, 'message': 'OK', 'data': data}),
    200,
    headers: {'content-type': 'application/json'},
  );
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // GetStorage needs a documents directory; point it at a temp folder.
    final dir = await Directory.systemTemp.createTemp('anamarjorie_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => dir.path,
        );
    await GetStorage.init();
    await GetStorage().erase();
  });

  setUp(() {
    Get.put(
      ApiServices(baseUrl: 'http://test.local/api/v1', httpClient: _client),
    );
    AppBindings.init();
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('The plans can be chosen but not bought yet', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const GetMaterialApp(home: SubscriptionPricingView()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Subscription'), findsOneWidget);
    // Basic is the account's plan and one of the choices.
    expect(find.text('Basic'), findsNWidgets(2));
    expect(find.text('Current plan'), findsNWidgets(2));
    for (final plan in ['Silver', 'Gold']) {
      expect(find.text(plan), findsOneWidget);
    }
    expect(find.text('Continue with Silver'), findsOneWidget);
    await tester.ensureVisible(find.text('Gold'));
    await tester.tap(find.text('Gold'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Gold'));
    await tester.pump();
    expect(
      find.text('Plans cannot be changed yet. You have not been charged.'),
      findsOneWidget,
    );
    // Nothing was bought: the account still has its own plan.
    expect(find.text('Basic'), findsNWidgets(2));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Nothing to continue with on the plan the account has already.
    await tester.ensureVisible(find.text('Basic').last);
    await tester.tap(find.text('Basic').last);
    await tester.pumpAndSettle();
    final button = find.widgetWithText(FilledButton, 'This is your plan');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
  });

  testWidgets('Onboarding, auth, home, inspiration, favorites and more', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());

    // Welcome screen -> Sign In (no continent / child steps yet)
    expect(find.text('Get started'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your region'), findsNothing);
    expect(find.text('Welcome back'), findsOneWidget);

    // Sign In screen -> Forgot Password -> OTP -> Reset Password
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot your password?'), findsOneWidget);

    Get.toNamed(AppRoutes.otp);
    await tester.pumpAndSettle();
    expect(find.text('Check your email'), findsOneWidget);

    Get.toNamed(AppRoutes.resetPassword);
    await tester.pumpAndSettle();
    expect(find.text('Choose a new password'), findsOneWidget);

    Get.find<AuthController>().backToSignIn();
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    // Sign up -> step 1: regions come from GET /regions
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your region'), findsOneWidget);
    await tester.tap(find.text('Europe'));
    await tester.pump();
    expect(Get.find<OnboardingController>().selectedContinent.value, 'Europe');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // step 2: Child's Name -> Sign Up form
    expect(find.text('What’s your child’s name?'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), ' Eleanor ');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Create your diary'), findsOneWidget);
    expect(OnboardingDraft.childName, 'Eleanor');

    // Sign Up form -> email OTP -> Home (no paid plans to choose from yet)
    final signUpFields = find.byType(TextField);
    await tester.enterText(signUpFields.at(0), 'Mama Test');
    await tester.enterText(signUpFields.at(1), 'mama@example.com');
    await tester.enterText(signUpFields.at(2), 'secret123');
    await tester.enterText(signUpFields.at(3), 'secret123');
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Check your email'), findsOneWidget);
    expect(find.textContaining('finish creating your account'), findsOneWidget);
    expect(find.text('mama@example.com'), findsOneWidget);
    final auth = Get.find<AuthController>();
    expect(auth.otpFocusNode.hasFocus, isTrue);

    // Digits land in the boxes; only digits, and no more than five.
    await tester.enterText(find.byType(TextField), '9a8');
    await tester.pump();
    expect(auth.otpCode, '98');
    expect(find.text('9'), findsOneWidget);
    expect(find.text('-'), findsNWidgets(3));

    // A whole code at once, as pasted: the last digit sends it.
    await tester.enterText(find.byType(TextField), 'code: 123456');
    await tester.pumpAndSettle();
    expect(find.text('My Children'), findsOneWidget);
    expect(find.text('Monthly'), findsNothing);

    // Log out asks first -> Sign in -> Home
    await tester.pump(const Duration(seconds: 5)); // the last message goes away
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log out'));
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Test Mom'), findsOneWidget);
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out').last);
    await tester.pump();
    // Signing out clears the saved images on the real disk.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'mom@example.com');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    expect(find.text('Daily Inspiration'), findsOneWidget);
    expect(find.text('My Children'), findsOneWidget);
    expect(find.text(_quote), findsWidgets);

    // The card opens today's inspiration, which can be hearted there.
    await tester.tap(find.text('Daily Inspiration'));
    // Petals fall on this page, so it never settles.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(DailyInspirationView), findsOneWidget);
    expect(find.text('MORE INSPIRATION'), findsNothing);
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();
    expect(find.byType(DailyInspirationView), findsNothing);
    expect(find.text('My Children'), findsOneWidget);

    // A child opens their diary, and its button today's page, which saves itself.
    await tester.tap(find.text('Eleanor'));
    await tester.pumpAndSettle();
    expect(find.text('Memories'), findsOneWidget);
    await tester.tap(find.text('Add New Memory'));
    await tester.pumpAndSettle();
    expect(find.text('Eleanor'), findsOneWidget);
    expect(find.byTooltip('More options'), findsOneWidget);
    expect(find.text('Write here. It saves by itself.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // The month opens the calendar, no pop-up.
    await tester.tap(find.text(AppDate.monthTitle(AppDate.today())));
    await tester.pumpAndSettle();
    expect(find.text('Memory saved'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('My Children'), findsOneWidget);

    // The card for a bigger plan opens the plans, with Silver selected.
    await tester.ensureVisible(find.text('Upgrade Plan'));
    await tester.tap(find.text('Upgrade Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Silver'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();

    // Favorites tab (GET /favorites) -> open the inspiration -> back
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Favorites'), findsNWidgets(2));
    expect(find.text('Inspiration'), findsOneWidget);

    await tester.tap(find.textContaining('Every day is a new').last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(DailyInspirationView), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Favorites'), findsNWidgets(2));

    // Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Test Mom'), findsOneWidget);
    await tester.tap(find.text('Region'));
    await tester.pumpAndSettle();
    expect(find.text('Africa'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Test Mom'));
    await tester.pumpAndSettle();
    expect(find.text('Personal details'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('FAQ'));
    await tester.tap(find.text('FAQ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("What is Mom's Diary?"));
    await tester.pump();
    expect(find.text('A private diary.'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();

    // Children: a name typed but not saved is gone the next time.
    await tester.ensureVisible(find.text('Children'));
    await tester.tap(find.text('Children'));
    await tester.pumpAndSettle();
    for (final typed in ['Eleanor and more', '']) {
      await tester.tap(find.text('Eleanor'));
      await tester.pumpAndSettle();
      expect(find.text('Child info'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Eleanor'), findsOneWidget);
      await tester.enterText(find.byType(TextField), typed);
      Get.back();
      await tester.pumpAndSettle();
    }
    Get.back();
    await tester.pumpAndSettle();

    // The Subscription page opens from the profile.
    expect(find.text('Basic plan'), findsOneWidget);
    await tester.ensureVisible(find.text('Subscription'));
    await tester.tap(find.text('Subscription'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a plan'), findsOneWidget);
  });
}
