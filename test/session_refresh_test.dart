import 'dart:async';
import 'dart:convert';
import 'dart:io' show Directory;

import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/util/storage_service.dart';
import 'package:anamarjorie/features/more/controllers/more_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _More extends MoreController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('session_refresh_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    await GetStorage.init();
  });
  setUp(() async {
    await StorageService.saveToken('expired');
    await StorageService.saveRefreshToken('refresh');
  });

  test(
    'concurrent requests share a refresh and replay with fresh credentials',
    () async {
      final refreshStarted = Completer<void>();
      final refreshed = Completer<http.Response>();
      final client = MockClient((request) async {
        if (request.url.path == '/auth/token/refresh') {
          expect(request.headers.containsKey('Authorization'), isFalse);
          expect(jsonDecode(request.body), {'refresh': 'refresh'});
          refreshStarted.complete();
          return refreshed.future;
        }
        return request.headers['Authorization'] == 'Bearer fresh'
            ? http.Response('{"data":"ok"}', 200)
            : http.Response('{}', 401);
      });
      final api = ApiServices(baseUrl: 'http://test.local', httpClient: client);
      final reads = Future.wait([api.get('/one'), api.get('/two')]);
      await refreshStarted.future;
      refreshed.complete(http.Response('{"data":{"access":"fresh"}}', 200));
      expect((await reads).map((r) => r.data), ['ok', 'ok']);
      expect(StorageService.accessToken, 'fresh');
    },
  );

  testWidgets('a changed password keeps this phone signed in', (tester) async {
    final sent = <String>[];
    var answer = '{"data":{"access":"new","refresh":"new-refresh"}}';
    addTearDown(Get.reset);
    Get.put(
      ApiServices(
        baseUrl: 'http://test.local',
        httpClient: MockClient((request) async {
          sent.add(request.url.path);
          return http.Response(answer, 200);
        }),
      ),
    );
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    final more = Get.put<MoreController>(_More());
    Future<void> change(String password) async {
      more.oldPasswordController.text = 'old-password';
      more.newPasswordController.text = password;
      more.confirmPasswordController.text = password;
      await tester.runAsync(more.saveChangedPassword);
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 5));
    }

    await change('seven77');
    expect(sent, isEmpty);
    await change('eight888');
    expect(sent, ['/auth/change-password']);
    expect(StorageService.accessToken, 'new');
    expect(StorageService.refreshToken, 'new-refresh');

    // An older server sends no new sign-in; the one on the phone stays.
    answer = '{"data":null}';
    await change('nine-9999');
    expect(StorageService.accessToken, 'new');
  });

  test('only a rejected refresh expires the session', () async {
    var expired = 0;
    var status = 503;
    final api = ApiServices(
      baseUrl: 'http://test.local',
      onUnauthorized: () {
        expired++;
      },
      httpClient: MockClient(
        (req) async => http.Response(
          '{}',
          req.url.path == '/auth/token/refresh' ? status : 401,
        ),
      ),
    );
    await expectLater(
      api.get('/today', silent: true),
      throwsA(isA<HttpException>()),
    );
    expect(expired, 0);
    status = 401;
    await expectLater(
      api.get('/today', silent: true),
      throwsA(isA<HttpException>()),
    );
    expect(expired, 1);
  });
}
