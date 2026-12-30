import 'dart:convert';
import 'dart:io' show Directory, SocketException;

import 'package:anamarjorie/core/bindings/app_bindings.dart';
import 'package:anamarjorie/core/services/api/services/api_cache.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/util/app_date.dart';
import 'package:anamarjorie/core/util/storage_service.dart';
import 'package:anamarjorie/features/memories/data/memories_api.dart';
import 'package:anamarjorie/features/memories/data/note_drafts.dart';
import 'package:anamarjorie/features/memories/models/diary_page.dart';
import 'package:anamarjorie/routes/app_pages.dart';
import 'package:anamarjorie/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// A server with one memory today, that can be switched off.
class _Server {
  bool offline = false;
  int status = 200;
  String note = 'First steps';
  final today = AppDate.today();

  Map<String, dynamic> get _entry => {
    'id': 1,
    'child_id': 1,
    'date': AppDate.iso(today),
    'note': note,
    'media': <Object>[],
  };

  late final client = MockClient((request) async {
    if (offline) throw const SocketException('no route');
    if (status != 200) return http.Response('<html>', status);
    Object? data;
    switch (request.url.path) {
      case '/me':
        data = {
          'id': 1,
          'full_name': 'Ana',
          'email': 'ana@example.com',
          'children': [
            {'id': 1, 'name': 'Mia'},
          ],
        };
      case '/home':
        data = {
          'feature_card': {
            'title': 'Daily Inspiration',
            'daily_inspiration': 'Be here now',
            'date': AppDate.iso(today),
          },
          'memories': [_entry],
        };
      case '/entries' || '/favorites':
        data = request.url.path == '/entries' ? [_entry] : <Object>[];
      case final path when path.startsWith('/days/'):
        data = {'child_id': 1, 'date': AppDate.iso(today), 'entry': _entry};
      case final path when path.startsWith('/entries/'):
        note = (jsonDecode(request.body) as Map)['note'] as String;
        data = _entry;
    }
    return http.Response(jsonEncode({'success': true, 'data': data}), 200);
  });
}

/// An access token of account [id].
String _token(int id) {
  String part(Object value) => base64Url.encode(utf8.encode(jsonEncode(value)));
  return '${part({'alg': 'none'})}.${part({'user_id': id})}.x';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('offline_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    await GetStorage.init();
    await ApiCache.init();
  });
  late _Server server;
  late ApiServices services;
  setUp(() async {
    await GetStorage().erase();
    await ApiCache.clear();
    server = _Server();
    services = Get.put(
      ApiServices(baseUrl: 'http://test.local', httpClient: server.client),
    );
  });
  tearDown(Get.reset);

  test('only requests that ask for it fall back to the copy', () async {
    await services.get('/me', silent: true, cache: true);
    await services.get('/home', silent: true);
    server.offline = true;
    final me = await services.get('/me', silent: true, cache: true);
    expect(me.fromCache, isTrue);
    expect(me.asMap?['full_name'], 'Ana');
    expect(services.offline.value, isTrue);
    await expectLater(
      services.get('/home', silent: true),
      throwsA(isA<SocketException>()),
    );
    // Never loaded: there is nothing to show.
    await expectLater(
      services.get('/faqs', silent: true, cache: true),
      throwsA(isA<SocketException>()),
    );

    server.offline = false;
    expect((await services.get('/me', silent: true)).fromCache, isFalse);
    expect(services.offline.value, isFalse);
  });

  test(
    'a server that is down counts too, a refused request does not',
    () async {
      await services.get('/me', silent: true, cache: true);
      server.status = 502;
      final me = await services.get('/me', silent: true, cache: true);
      expect(me.fromCache, isTrue);
      server.status = 404;
      await expectLater(
        services.get('/me', silent: true, cache: true),
        throwsA(isA<HttpException>()),
      );
    },
  );

  test('the copies are never older than what was just saved', () async {
    final api = MemoriesApi(services);
    final day = server.today;
    final page = DiaryPage(1, day);
    await api.fetchDay(page, silent: true);
    await api.fetchMonth(1, day);
    await api.saveNote(page, 'Second steps');
    server.offline = true;
    final copy = await api.fetchDay(page, silent: true);
    expect(copy.isCopy, isTrue);
    expect(copy.entry?.note, 'Second steps');
    expect((await api.fetchMonth(1, day)).single.note, 'Second steps');

    // A removed day is gone from the copies as well.
    server.offline = false;
    await api.saveNote(page, '');
    server.offline = true;
    expect((await api.fetchDay(page, silent: true)).entry, isNull);
    expect(await api.fetchMonth(1, day), isEmpty);
  });

  test(
    'logout removes the copies, unsent notes wait for their account',
    () async {
      final page = DiaryPage(1, DateTime(2026, 12, 17));
      await StorageService.saveToken(_token(1));
      await StorageService.write('app_lang_code', 'es');
      await services.get('/me', silent: true, cache: true);
      NoteDrafts.save(page, 'Mine', base: '');
      expect(NoteDrafts.of(page)?.note, 'Mine');

      await StorageService.logout();
      expect(StorageService.hasToken, isFalse);
      expect(StorageService.read<String>('app_lang_code'), 'es');
      expect(ApiCache.read('en /me'), isNull);
      expect(NoteDrafts.of(page), isNull);

      await StorageService.saveToken(_token(2));
      expect(NoteDrafts.all(), isEmpty, reason: 'another account');
      await StorageService.saveToken(_token(1));
      expect(NoteDrafts.all().single.note, 'Mine');
      NoteDrafts.clear();
      expect(NoteDrafts.all(), isEmpty);
    },
  );

  testWidgets('every tab still shows its page without a connection', (
    tester,
  ) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const notice = 'Can’t connect. Showing your saved pages.';

    Future<void> start() async {
      AppBindings.init();
      await tester.pumpWidget(
        GetMaterialApp(initialRoute: AppRoutes.home, getPages: AppPages.pages),
      );
      await tester.pumpAndSettle();
    }

    Future<void> stop() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }

    await start();
    expect(find.text('Mia'), findsOneWidget);
    expect(find.text(notice), findsNothing);
    await stop();

    // The next day in the tunnel.
    Get.reset();
    server.offline = true;
    services = Get.put(
      ApiServices(baseUrl: 'http://test.local', httpClient: server.client),
    );
    await start();
    expect(find.text(notice), findsOneWidget);
    expect(find.text('Hello, Ana'), findsOneWidget);
    expect(find.text('Be here now'), findsOneWidget);
    expect(find.text('Mia'), findsOneWidget);
    await tester.tap(find.text('Mia'));
    await tester.pumpAndSettle();
    expect(find.text('First steps'), findsOneWidget);
    expect(find.text(notice), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('ana@example.com'), findsOneWidget);

    server
      ..offline = false
      ..note = 'Second steps';
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text(notice), findsNothing);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mia'));
    await tester.pumpAndSettle();
    expect(find.text('Second steps'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await stop();
  });
}
