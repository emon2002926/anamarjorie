import 'dart:async';
import 'dart:convert';
import 'dart:io' show Directory;

import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/util/storage_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('session_refresh_test');
    addTearDown(() => dir.delete(recursive: true));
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
