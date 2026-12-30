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
  double price,
  double yearly, {
  required int? children,
  required int photos,
  required int videos,
  required int audio,
  int videoMinutes = 0,
  int audioMinutes = 1,
  int storage = 1,
}) => {
  'id': id,
  'name': id,
  'price': price,
  'price_year': yearly,
  'currency': 'USD',
  'interval': price == 0 ? null : 'month',
  'max_children': children,
  'max_photos': photos,
  'max_videos': videos,
  'max_audio': audio,
  'max_video_seconds': videoMinutes * 60,
  'max_audio_seconds': audioMinutes * 60,
  'storage_gb': storage,
  'features': ['Old text'],
};

Map<String, Object?> _silver({double price = 3.99, int photos = 5}) => _plan(
  'Silver',
  price,
  29.99,
  children: 3,
  photos: photos,
  videos: 1,
  audio: 5,
  videoMinutes: 3,
  audioMinutes: 5,
  storage: 15,
);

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
      _plan('Basic', 0, 0, children: 1, photos: 1, videos: 0, audio: 1),
      _silver(),
      _plan(
        'Gold',
        6.99,
        49.99,
        children: null,
        photos: 20,
        videos: 3,
        audio: 10,
        videoMinutes: 3,
        audioMinutes: 10,
        storage: 30,
      ),
    ];
    current = 'Basic';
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
    expect(find.text('Switch to Silver'), findsOneWidget);
    await choose(tester, 'Gold');
    await tester.tap(find.text('Switch to Gold'));
    await tester.pumpAndSettle();
    expect(sent, ['{"plan":"Gold"}']);
    expect(find.text('You are now on the Gold plan.'), findsOneWidget);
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
    await choose(tester, 'Basic');
    await tester.tap(find.text('Switch to Basic'));
    await tester.pumpAndSettle();
    expect(controller.currentPlan.id, 'Basic');
    await choose(tester, 'Silver');
    await tester.tap(find.text('Switch to Silver'));
    await tester.pumpAndSettle();
    Get.back();
    await tester.pumpAndSettle();
    expect(find.text('Silver plan'), findsOneWidget);

    // Without a connection the profile still knows the new plan.
    online = false;
    await controller.loadProfile();
    expect(controller.currentPlan.id, 'Silver');
    expect(controller.profileLoadFailed.value, isFalse);
    await close(tester);
  });

  testWidgets('the cards show what the server allows', (tester) async {
    plans[1] = _silver(price: 3.49, photos: 4);
    final controller = await open(tester);
    expect(find.text(r'$3.49 / month'), findsOneWidget);
    expect(find.text('Up to 4 photos per day'), findsOneWidget);
    expect(
      find.text('Up to 5 voice recordings per day, up to 5 min each'),
      findsOneWidget,
    );
    expect(find.text('Old text'), findsNothing);

    // Changed on the server while the page is open.
    plans[1] = _silver(price: 3.49, photos: 6);
    await controller.loadPlans();
    await tester.pumpAndSettle();
    expect(find.text('Up to 6 photos per day'), findsOneWidget);
    await close(tester);
  });

  testWidgets('every card says what the client’s table says', (tester) async {
    await open(tester);
    for (final text in [
      // Basic
      '1 child',
      '1 photo per day',
      '1 voice recording per day, up to 1 min',
      '1 GB of storage',
      // Silver
      'Up to 3 children',
      'Up to 5 photos per day',
      '1 video per day, up to 3 min',
      'Up to 5 voice recordings per day, up to 5 min each',
      '15 GB of storage',
      // Gold
      'As many children as you like',
      'Up to 20 photos per day',
      'Up to 3 videos per day, up to 3 min each',
      'Up to 10 voice recordings per day, up to 10 min each',
      '30 GB of storage',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Unlimited writing'), findsNWidgets(3));
    await close(tester);
  });

  testWidgets('a year costs less than twelve months', (tester) async {
    await open(tester);
    expect(find.text('Free'), findsOneWidget);
    expect(find.text(r'$3.99 / month'), findsOneWidget);
    expect(find.text(r'$6.99 / month'), findsOneWidget);
    expect(find.textContaining('Save'), findsNothing);
    await tester.tap(find.text('Yearly'));
    await tester.pumpAndSettle();
    expect(find.text(r'$29.99 / year'), findsOneWidget);
    expect(find.text('Save 37%'), findsOneWidget);
    expect(find.text(r'$49.99 / year'), findsOneWidget);
    expect(find.text('Save 40%'), findsOneWidget);
    expect(find.text('Free'), findsOneWidget);
    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();
    expect(find.text(r'$3.99 / month'), findsOneWidget);
    await close(tester);
  });

  testWidgets('an older server or no connection leaves the app its own list', (
    tester,
  ) async {
    plans = [
      plans.first,
      {..._silver(), 'id': 'Premium', 'name': 'Premium'},
    ];
    final controller = await open(tester);
    void expectOwnList() => expect(
      [for (final plan in controller.plans) (plan.id, plan.maxPhotos)],
      [('Basic', 1), ('Silver', 5), ('Gold', 20)],
    );
    expectOwnList();
    expect(find.text('Premium'), findsNothing);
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
    await tester.tap(find.text('Continue with Silver'));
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
    await tester.tap(find.text('Switch to Silver'));
    await tester.pumpAndSettle();
    expect(find.text('Not now.'), findsOneWidget);
    expect(controller.currentPlan.id, 'Basic');
    expect(button(tester).onPressed, isNotNull);
    testing = true;
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch to Silver'));
    await tester.pumpAndSettle();
    expect(controller.currentPlan.id, 'Silver');
    await close(tester);
  });

  testWidgets('fits a small phone with big text in Spanish', (tester) async {
    GetStorage().write('app_lang_code', 'es');
    await open(tester, size: const Size(320, 568), textScale: 1.6);
    await tester.ensureVisible(find.text('Anual'));
    await tester.tap(find.text('Anual'));
    await tester.pumpAndSettle();
    expect(find.text('Ahorra 40 %'), findsOneWidget);
    await choose(tester, 'Oro');
    expect(
      find.text('Hasta 3 videos por día, de hasta 3 min por archivo'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cambiar a Oro'));
    await tester.pumpAndSettle();
    expect(find.text('Ahora tienes el plan Oro.'), findsOneWidget);
    await close(tester);
    GetStorage().write('app_lang_code', 'en');
    Get.find<LanguageController>().onInit();
  });
}
