import 'dart:convert';
import 'dart:io';

import 'package:anamarjorie/core/constants/language_controller.dart';
import 'package:anamarjorie/core/services/api/services/api_cache.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/more/controllers/more_controller.dart';
import 'package:anamarjorie/features/more/data/more_api.dart';
import 'package:anamarjorie/features/more/views/more_view.dart';
import 'package:anamarjorie/features/more/views/subscription_pricing_view.dart';
import 'package:anamarjorie/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// What the server sends for a plan (billing/plans.py).
Map<String, Object?> _plan(
  String id,
  double price, {
  required int photos,
  required int videos,
  required int audio,
}) => {
  'id': id,
  'name': id,
  'price': price,
  'currency': 'USD',
  'interval': price == 0 ? null : 'month',
  'max_photos': photos,
  'max_videos': videos,
  'max_audio': audio,
  'features': ['Old text'],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('subscription_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    await GetStorage.init();
    await ApiCache.init();
  });
  setUp(() async {
    await GetStorage().erase();
    await ApiCache.clear();
  });

  late List<Map<String, Object?>> plans;
  late String current;
  late bool testing;
  late bool online;
  final sent = <String>[];

  setUp(() {
    plans = [
      _plan('Free', 0, photos: 1, videos: 0, audio: 1),
      _plan('Standard', 2.99, photos: 3, videos: 0, audio: 1),
      _plan('Premium', 4.99, photos: 5, videos: 1, audio: 1),
      _plan('Pro', 9.99, photos: 10, videos: 3, audio: 3),
    ];
    current = 'Free';
    testing = online = true;
    sent.clear();
  });

  http.Response answer(Object? data, [int status = 200, String text = '']) =>
      http.Response(
        jsonEncode({'success': status == 200, 'message': text, 'data': data}),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );

  Map<String, Object?> me() => {
    'id': 1,
    'full_name': 'Ana',
    'email': 'ana@example.com',
    'plan': plans.firstWhere((plan) => plan['id'] == current),
    'plan_testing': testing,
  };

  Future<http.Response> serve(http.Request request) async {
    if (!online) throw const SocketException('offline');
    switch (request.url.path) {
      case '/me':
        return answer(me());
      case '/plans':
        return answer(plans);
      case '/subscription/change':
        sent.add(request.body);
        if (!testing) return answer(null, 403, 'Not now.');
        current = (jsonDecode(request.body) as Map)['plan'] as String;
        return answer(me());
    }
    return answer(null, 404);
  }

  Future<MoreController> open(
    WidgetTester tester, {
    Size size = const Size(412, 915),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    final services = Get.put(
      ApiServices(baseUrl: 'http://test.local', httpClient: MockClient(serve)),
    );
    Get.put(LanguageController());
    final controller = Get.put(MoreController(api: MoreApi(services)));
    await tester.pumpWidget(
      GetMaterialApp(
        home: const Scaffold(body: MoreView()),
        getPages: [
          GetPage(
            name: AppRoutes.subscriptionPricing,
            page: () => const SubscriptionPricingView(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    controller.openSubscription();
    await tester.pumpAndSettle();
    return controller;
  }

  Future<void> choose(WidgetTester tester, String plan) async {
    await tester.ensureVisible(find.text(plan).last);
    await tester.tap(find.text(plan).last);
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  const note = 'Test phase: switching is free, nothing is charged.';
  FilledButton button(WidgetTester tester) =>
      tester.widget(find.byType(FilledButton));

  testWidgets('in the test phase the user moves to the plan at once', (
    tester,
  ) async {
    final controller = await open(tester);
    expect(find.text(note), findsOneWidget);
    expect(find.text('Switch to Premium'), findsOneWidget);
    await choose(tester, 'Pro');
    await tester.tap(find.text('Switch to Pro'));
    await tester.pumpAndSettle();
    expect(sent, ['{"plan":"Pro"}']);
    expect(find.text('You are now on the Pro plan.'), findsOneWidget);
    // It must not cover the button: the next switch can follow right away.
    expect(
      tester.getRect(find.byType(SnackBar)).bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(FilledButton)).top),
    );
    expect(find.text('This is your plan'), findsOneWidget);
    expect(button(tester).onPressed, isNull);
    // Nobody is billed, so the page must not say so.
    expect(find.textContaining('Billed'), findsNothing);
    expect(find.text('Active'), findsOneWidget);
    expect(controller.currentPlan.maxPerDay('video'), 3);

    // And down again, to the free one too.
    await choose(tester, 'Free');
    await tester.tap(find.text('Switch to Free'));
    await tester.pumpAndSettle();
    expect(controller.currentPlan.id, 'Free');
    await choose(tester, 'Standard');
    await tester.tap(find.text('Switch to Standard'));
    await tester.pumpAndSettle();
    Get.back();
    await tester.pumpAndSettle();
    expect(find.text('Standard plan'), findsOneWidget);

    // Without a connection the profile still knows the new plan.
    online = false;
    await controller.loadProfile();
    expect(controller.currentPlan.id, 'Standard');
    expect(controller.profileLoadFailed.value, isFalse);
    await close(tester);
  });

  testWidgets('the cards show what the server allows', (tester) async {
    plans[1] = _plan('Standard', 3.49, photos: 4, videos: 1, audio: 2);
    final controller = await open(tester);
    expect(find.text(r'$3.49 / month'), findsOneWidget);
    expect(find.text('Up to 4 photos per day'), findsOneWidget);
    expect(find.text('Up to 2 voice recordings per day'), findsOneWidget);
    expect(find.text('Old text'), findsNothing);

    // Changed on the server while the page is open.
    plans[1] = _plan('Standard', 3.49, photos: 6, videos: 1, audio: 2);
    await controller.loadPlans();
    await tester.pumpAndSettle();
    expect(find.text('Up to 6 photos per day'), findsOneWidget);
    await close(tester);
  });

  testWidgets('an older server or no connection leaves the app its own list', (
    tester,
  ) async {
    plans = [
      plans.first,
      _plan('Monthly', 4.99, photos: 5, videos: 1, audio: 1),
      _plan('Yearly', 49.99, photos: 5, videos: 1, audio: 1),
    ];
    final controller = await open(tester);
    void expectOwnList() => expect(
      [for (final plan in controller.plans) (plan.id, plan.maxPhotos)],
      [('Free', 1), ('Standard', 3), ('Premium', 5), ('Pro', 10)],
    );
    expectOwnList();
    expect(find.text('Monthly'), findsNothing);
    online = false;
    await ApiCache.clear();
    await controller.loadPlans();
    expectOwnList();
    await close(tester);
  });

  testWidgets('outside the test phase nothing is sent', (tester) async {
    testing = false;
    await open(tester);
    expect(find.text(note), findsNothing);
    await tester.tap(find.text('Continue with Premium'));
    await tester.pumpAndSettle();
    expect(
      find.text('Plans cannot be changed yet. You have not been charged.'),
      findsOneWidget,
    );
    expect(sent, isEmpty);
    await close(tester);
  });

  testWidgets('a switch that fails keeps the plan and can be tried again', (
    tester,
  ) async {
    final controller = await open(tester);
    // The test phase ended while the page was open.
    testing = false;
    await tester.tap(find.text('Switch to Premium'));
    await tester.pumpAndSettle();
    expect(find.text('Not now.'), findsOneWidget);
    expect(controller.currentPlan.id, 'Free');
    expect(button(tester).onPressed, isNotNull);
    testing = true;
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch to Premium'));
    await tester.pumpAndSettle();
    expect(controller.currentPlan.id, 'Premium');
    await close(tester);
  });

  testWidgets('fits a small phone with big text in Spanish', (tester) async {
    GetStorage().write('app_lang_code', 'es');
    await open(tester, size: const Size(320, 568), textScale: 1.6);
    await choose(tester, 'Pro');
    expect(find.text('Hasta 3 videos por día'), findsOneWidget);
    await tester.tap(find.text('Cambiar a Pro'));
    await tester.pumpAndSettle();
    expect(find.text('Ahora tienes el plan Pro.'), findsOneWidget);
    await close(tester);
    GetStorage().write('app_lang_code', 'en');
    Get.find<LanguageController>().onInit();
  });
}
