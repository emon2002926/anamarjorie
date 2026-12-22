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
import 'package:anamarjorie/features/auth/controllers/auth_controller.dart';
import 'package:anamarjorie/features/onboarding/controllers/onboarding_controller.dart';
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

const _freePlan = {
  'id': 'Free',
  'name': 'Free',
  'price': 0,
  'interval': null,
  'features': ['1 photo per day'],
};

final _user = {
  'id': 1,
  'full_name': 'Test Mom',
  'email': 'mom@example.com',
  'address': '',
  'avatar_url': '',
  'region': {'id': 1, 'name': 'Europe'},
  'notifications_enabled': false,
  'plan': _freePlan,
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
      return {'access': 'test-access', 'refresh': 'test-refresh', 'user': _user};
    case ('POST', '/auth/login'):
      return {'access': 'test-access', 'refresh': 'test-refresh', 'user': _user};
    case ('GET', '/me'):
      return _user;
    case ('GET', '/today'):
      return _day();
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
    Get.put(ApiServices(baseUrl: 'http://test.local/api/v1', httpClient: _client));
    AppBindings.init();
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Pricing displays static plans without purchase actions', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const GetMaterialApp(home: SubscriptionPricingView()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Subscription & Pricing'), findsOneWidget);
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Yearly'), findsOneWidget);
    expect(find.text('Paid plans are currently unavailable.'), findsOneWidget);
    expect(find.text('Restore Purchases'), findsNothing);
  });

  testWidgets('Onboarding, auth, home, inspiration, favorites and more', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());

    // Welcome screen -> Sign In (no continent / child steps yet)
    expect(find.text('GET STARTED'), findsOneWidget);
    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();
    expect(find.text('Select Your Continent'), findsNothing);
    expect(find.text('Sign In'), findsOneWidget);

    // Sign In screen -> Forgot Password -> OTP -> Reset Password
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.text('Forget Password'), findsOneWidget);

    Get.toNamed(AppRoutes.otp);
    await tester.pumpAndSettle();
    expect(find.text('Enter Your OTP'), findsOneWidget);

    Get.toNamed(AppRoutes.resetPassword);
    await tester.pumpAndSettle();
    expect(find.text('Reset Your Password'), findsOneWidget);

    Get.find<AuthController>().backToSignIn();
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsOneWidget);

    // Sign Up -> step 1: regions come from GET /regions
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Select Your Continent'), findsOneWidget);
    expect(find.text('Choose a region to inspire your daily diary pages.'), findsOneWidget);
    await tester.tap(find.text('Europe'));
    await tester.pump();
    expect(Get.find<OnboardingController>().selectedContinent.value, 'Europe');

    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();

    // step 2: Child's Name -> Sign Up form
    expect(find.text('Enter Your Child’s Name'), findsOneWidget);
    await tester.tap(find.text('+ Add Child'));
    await tester.pump();
    expect(find.byType(TextField), findsNWidgets(2));

    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();
    expect(find.text('Create Your Legacy'), findsOneWidget);

    // Sign Up form -> email OTP -> Subscription (static plans)
    final signUpFields = find.byType(TextField);
    await tester.enterText(signUpFields.at(0), 'Mama Test');
    await tester.enterText(signUpFields.at(1), 'mama@example.com');
    await tester.enterText(signUpFields.at(2), 'secret123');
    await tester.enterText(signUpFields.at(3), 'secret123');
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Enter Your OTP'), findsOneWidget);
    expect(find.textContaining('finish creating your account'), findsOneWidget);
    final otpBoxes = find.byType(TextField);
    for (var i = 0; i < 5; i++) {
      await tester.enterText(otpBoxes.at(i), '${i + 1}');
    }
    await tester.tap(find.text('CONFIRM'));
    await tester.pumpAndSettle();

    expect(find.text('Free'), findsWidgets);
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Yearly'), findsOneWidget);
    expect(find.text('Paid plans are currently unavailable.'), findsOneWidget);

    // Back to Sign In (same way the app returns after a reset) -> Home
    Get.find<AuthController>().backToSignIn();
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'mom@example.com');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    expect(find.text('Daily Inspiration'), findsOneWidget);
    expect(find.text('My Memories'), findsOneWidget);
    expect(find.text(_quote), findsWidgets);

    // Daily Inspiration: no MORE INSPIRATION button any more
    await tester.tap(find.text('Daily Inspiration'));
    await tester.pumpAndSettle();
    expect(find.text('SKIP'), findsOneWidget);
    expect(find.text('MORE INSPIRATION'), findsNothing);

    await tester.tap(find.text('SKIP'));
    await tester.pumpAndSettle();
    expect(find.text('My Memories'), findsOneWidget);

    // Tap '+' to open new MemoryDetailView
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('BACK'), findsOneWidget);
    expect(find.text('SAVE'), findsOneWidget);
    expect(find.text('Type Here...'), findsOneWidget);

    await tester.tap(find.text('BACK'));
    await tester.pumpAndSettle();
    expect(find.text('My Memories'), findsOneWidget);

    // Memories tab has the calendar; bottom nav stays visible
    await tester.tap(find.text('Memories').last);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.calendar_month_outlined), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Favorite'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);

    // Favorite tab (GET /favorites) -> open the day -> CLOSE
    await tester.tap(find.text('Favorite'));
    await tester.pumpAndSettle();
    expect(find.text('Favorite'), findsNWidgets(2));

    await tester.tap(find.textContaining('Every day is a new').first);
    await tester.pumpAndSettle();
    expect(find.text('CLOSE'), findsOneWidget);
    expect(find.text('MORE INSPIRATION'), findsNothing);

    await tester.tap(find.text('CLOSE'));
    await tester.pumpAndSettle();
    expect(find.text('Favorite'), findsNWidgets(2));

    // More tab: Change Region sits under Personal Details
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Personal Details'), findsOneWidget);
    expect(find.text('Change Continental'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Change Region')).dy,
      greaterThan(tester.getTopLeft(find.text('Personal Details')).dy),
    );
    expect(find.text('Log Out'), findsOneWidget);
    expect(find.text('Test Mom'), findsOneWidget);

    await tester.tap(find.text('Change Region'));
    await tester.pumpAndSettle();
    expect(find.text('Select Region'), findsOneWidget);
    expect(find.text('Africa'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Personal Details'));
    await tester.pumpAndSettle();
    expect(find.text('Profile Update'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text("Faq's"));
    await tester.tap(find.text("Faq's"));
    await tester.pumpAndSettle();
    expect(find.text("FAQ's"), findsOneWidget);
    await tester.tap(find.text("What is Mom's Diary?"));
    await tester.pump();

    Get.back();
    await tester.pumpAndSettle();

    // Plan badge -> Subscription & Pricing (static plans)
    final planBadge = find.text('Free').first;
    await tester.ensureVisible(planBadge);
    await tester.pumpAndSettle();
    await tester.tap(planBadge);
    await tester.pumpAndSettle();
    expect(find.text('Subscription & Pricing'), findsOneWidget);
    expect(find.text('Yearly'), findsOneWidget);
    expect(find.text('Paid plans are currently unavailable.'), findsOneWidget);
    expect(find.textContaining('Save'), findsOneWidget);
  });
}
