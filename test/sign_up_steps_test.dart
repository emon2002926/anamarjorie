import 'dart:async';
import 'dart:convert';
import 'dart:io' show Directory;

import 'package:anamarjorie/core/bindings/app_bindings.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/auth/data/auth_api.dart';
import 'package:anamarjorie/main.dart';
import 'package:anamarjorie/routes/app_routes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('sign_up_steps_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    await GetStorage.init();
    await GetStorage().erase();
  });

  /// While set, signing in waits for it.
  Completer<void>? gate;
  var logins = 0;

  Future<void> openSignIn(WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    logins = 0;
    Get.put(
      ApiServices(
        baseUrl: 'http://test.local',
        httpClient: MockClient((request) async {
          if (request.url.path == '/auth/login') {
            logins++;
            await gate?.future;
            return http.Response(
              jsonEncode({'success': false, 'message': 'Wrong password.'}),
              401,
            );
          }
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {'id': 1, 'name': 'Europe'},
              ],
            }),
            200,
          );
        }),
      ),
    );
    AppBindings.init();
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  }

  testWidgets('the button shows that it is working and sends only once', (
    tester,
  ) async {
    await openSignIn(tester);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'ana@example.com');
    await tester.enterText(fields.at(1), 'secret123');
    gate = Completer<void>();
    addTearDown(() => gate = null);
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(logins, 1);
    gate!.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Wrong password.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('an error goes away while typing and stays on its own page', (
    tester,
  ) async {
    await openSignIn(tester);
    const invalid = 'Please enter a valid email address.';
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text(invalid), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'a');
    await tester.pump();
    expect(find.text(invalid), findsNothing);

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send code'));
    await tester.pump();
    expect(find.text(invalid), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text(invalid), findsNothing);
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text(invalid), findsNothing);
  });

  test('the account is made with one child, or none', () async {
    final sent = <Object?>[];
    final api = AuthApi(
      ApiServices(
        baseUrl: 'http://test.local',
        httpClient: MockClient((request) async {
          sent.add((jsonDecode(request.body) as Map)['children']);
          return http.Response('{"success": true, "data": {}}', 200);
        }),
      ),
    );
    for (final name in ['Mia', '']) {
      await api.register(
        fullName: 'Ana',
        email: 'ana@example.com',
        password: 'secret123',
        code: '12345',
        childName: name,
      );
    }
    expect(sent, [
      ['Mia'],
      <String>[],
    ]);
  });

  testWidgets('every sign-up step has a back arrow', (tester) async {
    await openSignIn(tester);
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 3'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Step 3 of 3'), findsOneWidget);

    for (final page in ['Step 2 of 3', 'Step 1 of 3', 'Welcome back']) {
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text(page), findsOneWidget);
    }

    // The phone's back button does the same.
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    for (final page in ['Step 1 of 3', 'Welcome back']) {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(page), findsOneWidget);
    }
  });

  testWidgets('"Next" on the keyboard walks through the sign-up form', (
    tester,
  ) async {
    await openSignIn(tester);
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    for (var step = 1; step < 3; step++) {
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
    }
    final fields = find.byType(TextField);
    await tester.tap(fields.first);
    await tester.pump();
    // The eye button inside the password field is not a stop.
    const typed = ['Nina', 'nina@example.com', 'secret123', 'secret124'];
    for (final text in typed) {
      tester.testTextInput.enterText(text);
      await tester.testTextInput.receiveAction(
        text == typed.last ? TextInputAction.done : TextInputAction.next,
      );
      await tester.pump();
    }
    expect([
      for (final field in tester.widgetList<TextField>(fields))
        field.controller!.text,
    ], typed);
    expect(find.text('The two passwords are not the same.'), findsOneWidget);
  });

  testWidgets('on an iPhone the first step can be swiped away', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await openSignIn(tester);
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.signUpSetup);
    final swipe = await tester.startGesture(const Offset(4, 300));
    for (var i = 0; i < 12; i++) {
      await swipe.moveBy(const Offset(30, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await swipe.up();
    await tester.pumpAndSettle();
    final route = Get.currentRoute;
    debugDefaultTargetPlatformOverride = null;
    expect(route, AppRoutes.signIn);
  });

  testWidgets('after a password reset, Sign In no longer holds the old one', (
    tester,
  ) async {
    await openSignIn(tester);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'ana@example.com');
    await tester.enterText(fields.at(1), 'forgotten-one');
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    await tester.enterText(fields, 'ana@example.com');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    await tester.enterText(fields, '12345');
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(0), 'brand-new-one');
    await tester.enterText(fields.at(1), 'brand-new-one');
    await tester.tap(find.text('Save password'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    String typed(int field) =>
        tester.widget<TextField>(fields.at(field)).controller!.text;
    expect(typed(0), 'ana@example.com');
    expect(typed(1), isEmpty);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('sign-up links the Terms and the Privacy Policy', (tester) async {
    await openSignIn(tester);
    Get.toNamed(AppRoutes.signUp);
    await tester.pumpAndSettle();
    for (final (name, route) in [
      ('Terms & Conditions', AppRoutes.termsConditions),
      ('Privacy Policy', AppRoutes.privacyPolicy),
    ]) {
      await tester.tapOnText(find.textRange.ofSubstring(name));
      await tester.pumpAndSettle();
      expect(Get.currentRoute, route);
      Get.back();
      await tester.pumpAndSettle();
    }
  });
}
