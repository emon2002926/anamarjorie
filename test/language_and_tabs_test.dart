import 'dart:io';

import 'package:anamarjorie/core/bindings/app_bindings.dart';
import 'package:anamarjorie/core/constants/language_controller.dart';
import 'package:anamarjorie/core/constants/strings/strings_base.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/auth/views/sign_in_view.dart';
import 'package:anamarjorie/features/base_screen/controllers/base_screen_controller.dart';
import 'package:anamarjorie/features/base_screen/views/base_screen_view.dart';
import 'package:anamarjorie/features/onboarding/models/region_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('anamarjorie_lang');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => dir.path,
        );
    await GetStorage.init();
  });

  setUp(() async {
    await GetStorage().erase();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    Get.put(
      ApiServices(
        baseUrl: 'http://test.local',
        httpClient: MockClient((_) async => http.Response('{}', 500)),
      ),
    );
  });
  tearDown(() {
    Get.reset();
    StringsBase.code = 'en';
  });

  test('starts in the phone language until the user picks one', () async {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    addTearDown(dispatcher.clearLocaleTestValue);
    dispatcher.localeTestValue = const Locale('es', 'MX');
    expect(LanguageController.initialLocale, const Locale('es'));
    expect(Get.put(LanguageController()).isSpanish, isTrue);

    dispatcher.localeTestValue = const Locale('fr');
    expect(LanguageController.initialLocale, const Locale('en'));

    dispatcher.localeTestValue = const Locale('es', 'MX');
    await GetStorage().write('app_lang_code', 'en');
    expect(LanguageController.initialLocale, const Locale('en'));
  });

  testWidgets('Sign In has a language button', (tester) async {
    AppBindings.init();
    // Test letters are square, so the page needs extra room.
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GetMaterialApp(home: SignInView()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Español'), findsOneWidget);
  });

  test('region names fall back to the name of an older server', () {
    final old = RegionModel.fromJson(const {'id': 1, 'name': 'Europe'});
    expect(old.displayName, 'Europe');
    final spanish = RegionModel.fromJson(const {
      'id': 1,
      'name': 'Europe',
      'display_name': 'Europa',
    });
    expect((spanish.name, spanish.displayName), ('Europe', 'Europa'));
  });

  testWidgets('the back button goes to Home first, then closes the app', (
    tester,
  ) async {
    AppBindings.init();
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final closed = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') closed.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(const GetMaterialApp(home: BaseScreenView()));
    final tabs = Get.find<BaseScreenController>();
    for (final tab in ['Favorites', 'Gallery', 'Profile']) {
      await tester.tap(find.text(tab).last);
      await tester.pump();
      expect(tabs.currentIndex.value, isNot(BaseScreenController.homeTab));
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(tabs.currentIndex.value, BaseScreenController.homeTab);
      expect(closed, isEmpty);
    }
    await tester.binding.handlePopRoute();
    expect(closed, hasLength(1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('memories are written from the page of a child only', (
    tester,
  ) async {
    AppBindings.init();
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GetMaterialApp(home: BaseScreenView()));
    final middles = [
      for (final tab in ['Home', 'Favorites', 'Gallery', 'Profile'])
        tester.getCenter(find.text(tab).last).dx,
    ];
    // Four equally wide tabs.
    for (final (i, middle) in middles.indexed) {
      expect(middle, moreOrLessEquals(412 / 4 * (i + 0.5)));
    }
    expect(find.byIcon(Icons.add), findsNothing);
    expect(find.text('Journal'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
