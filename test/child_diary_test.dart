import 'dart:async';
import 'dart:convert';
import 'dart:io' show Directory, SocketException;

import 'package:anamarjorie/core/bindings/app_bindings.dart';
import 'package:anamarjorie/core/constants/strings/strings_base.dart';
import 'package:anamarjorie/core/services/api/services/api_cache.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/util/app_date.dart';
import 'package:anamarjorie/core/util/storage_service.dart';
import 'package:anamarjorie/features/children/views/child_info_view.dart';
import 'package:anamarjorie/features/children/widgets/view_child_photo.dart';
import 'package:anamarjorie/features/daily_inspiration/controllers/daily_inspiration_controller.dart';
import 'package:anamarjorie/features/daily_inspiration/views/daily_inspiration_view.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/data/note_drafts.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/models/diary_page.dart';
import 'package:anamarjorie/features/memories/views/memories_view.dart';
import 'package:anamarjorie/features/memories/widgets/day_card.dart';
import 'package:anamarjorie/features/memories/widgets/photo_viewer.dart';
import 'package:anamarjorie/features/memories/widgets/week_strip.dart';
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

/// Answers like diary/api.py in the backend: every child has its own memories.
class _Server {
  final children = <Map<String, Object?>>[
    {'id': 1, 'name': 'Sophia', 'birthday': '2020-05-17', 'photo_url': ''},
    {'id': 2, 'name': 'Amelia', 'birthday': null, 'photo_url': ''},
  ];

  /// "child date" → note
  final notes = <String, String>{};
  final hearts = <(String, String)>{};
  final calls = <String>[];
  bool offline = false;

  /// Answers about this child wait until it is completed.
  (String, Completer<void>)? slow;

  Map<String, Object?>? _entry(String child, String date) =>
      switch (notes['$child $date']) {
        final note? => {
          'id': 1,
          'child_id': int.parse(child),
          'date': date,
          'note': note,
          'media': <Object>[],
          'is_favorite': hearts.contains((child, date)),
        },
        null => null,
      };

  Map<String, Object?> _day(String child, String date) => {
    'child_id': int.tryParse(child),
    'date': date,
    'quote': 'Quote of $date',
    'is_favorite': hearts.contains((child, date)),
    'entry': child.isEmpty ? null : _entry(child, date),
  };

  late final client = MockClient((request) async {
    final path = request.url.path;
    final query = request.url.queryParameters;
    final child = query['child'] ?? '';
    if (slow case (final id, final gate) when id == child) await gate.future;
    if (offline) throw const SocketException('no route');
    if (request.method != 'GET') calls.add('${request.method} ${request.url}');
    Map<String, dynamic> body() =>
        jsonDecode(request.body) as Map<String, dynamic>;
    if (child.isNotEmpty && !children.any((c) => '${c['id']}' == child)) {
      return http.Response('{"success": false}', 404);
    }
    Object? data;
    switch ((request.method, path.split('/').skip(1).toList())) {
      case ('GET', ['me']):
        data = {'id': 1, 'full_name': 'Ana', 'children': children};
      case ('GET', ['me', 'children', final id]):
        final known = children.firstWhere((c) => '${c['id']}' == id);
        final count = notes.keys.where((key) => key.startsWith('$id '));
        data = {...known, 'memories': count.length};
      case ('DELETE', ['me', 'children', final id]):
        children.removeWhere((c) => '${c['id']}' == id);
      case ('POST', ['me', 'children']):
        children.add({'id': 3, 'photo_url': '', ...body()});
        data = children.last;
      case ('GET', ['home']):
        data = {
          'feature_card': {
            'title': 'Daily Inspiration',
            'daily_inspiration': 'Be here now',
            'date': AppDate.iso(AppDate.today()),
          },
        };
      case ('GET', ['entries']):
        final month = query['month'];
        data = [
          for (final key in notes.keys.toList()..sort((a, b) => b.compareTo(a)))
            if (key.split(' ') case [
              final id,
              final date,
            ] when id == child && (month == null || date.startsWith(month)))
              _entry(id, date),
        ];
      case ('GET', ['days', final date]):
        data = _day(child, date);
      case ('PUT', ['entries', final date]):
        final note = body()['note'] as String;
        notes['$child $date'] = note;
        data = _entry(child, date);
        if (note.isEmpty) notes.remove('$child $date');
      case ('GET', ['favorites']):
        data = [for (final (child, date) in hearts) _day(child, date)];
      case ('POST', ['favorites']):
        hearts.add((child, body()['date'] as String));
        data = <String, Object?>{};
      case ('DELETE', ['favorites', final date]):
        hearts.remove((child, date));
      case ('GET', ['inspirations']):
        data = [
          for (var day = 28; day > 0; day--)
            _day('', '${query['month']}-${'$day'.padLeft(2, '0')}'),
        ];
    }
    return http.Response(
      jsonEncode({'success': true, 'data': data}),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('child_diary_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    await GetStorage.init();
    await ApiCache.init();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  final today = AppDate.today();
  final iso = AppDate.iso(today);
  late _Server server;
  late MemoriesController controller;

  setUp(() async {
    await GetStorage().erase();
    await ApiCache.clear();
    server = _Server();
  });

  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(412, 915),
    double textSize = 1,
    String language = 'en',
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textSize;
    tester.platformDispatcher.localeTestValue = Locale(language);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    addTearDown(Get.reset);
    addTearDown(() => StringsBase.code = 'en');
    Get.put(
      ApiServices(baseUrl: 'http://test.local', httpClient: server.client),
    );
    AppBindings.init();
    await tester.pumpWidget(
      GetMaterialApp(initialRoute: AppRoutes.home, getPages: AppPages.pages),
    );
    await tester.pumpAndSettle();
    controller = Get.find<MemoriesController>();
  }

  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 25));
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) =>
      tap(tester, find.byTooltip('Back').last);

  Future<void> write(WidgetTester tester, String child, String note) async {
    await tap(tester, find.text(child).last);
    await tap(tester, find.text('Add New Memory'));
    await tester.enterText(find.byType(TextField), note);
    await tester.pump(MemoriesController.autosaveDelay);
    await tester.pump();
    await back(tester);
  }

  testWidgets('the same day of two children stays apart', (tester) async {
    await start(tester);
    await write(tester, 'Sophia', 'First tooth');
    expect(find.byType(MemoriesView), findsOneWidget);
    expect(find.text('First tooth'), findsOneWidget);
    await back(tester);
    await write(tester, 'Amelia', 'First step');
    expect(find.text('First step'), findsOneWidget);
    expect(find.text('First tooth'), findsNothing);
    await back(tester);

    expect(server.notes, {'1 $iso': 'First tooth', '2 $iso': 'First step'});
    await tap(tester, find.text('Sophia'));
    expect(find.text('First tooth'), findsOneWidget);
    expect(find.text('First step'), findsNothing);
    // The page says whose it is.
    await tap(tester, find.text('First tooth'));
    expect(find.text('Sophia'), findsOneWidget);
    expect(find.text('Amelia'), findsNothing);
    await stop(tester);
  });

  testWidgets('the photo at the top of a diary opens over the screen', (
    tester,
  ) async {
    server.children[0]['photo_url'] = 'http://test.local/full.jpg';
    await start(tester);
    await tap(tester, find.text('Sophia'));

    await tester.tap(find.byType(ViewChildPhoto));
    // The spinner of a loading photo never comes to rest.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final viewer = tester.widget<PhotoViewer>(find.byType(PhotoViewer));
    expect(viewer.urls, ['http://test.local/full.jpg']);

    await tap(tester, find.byType(CloseButton));
    expect(find.byType(PhotoViewer), findsNothing);
    expect(find.byType(MemoriesView), findsOneWidget);
    await stop(tester);
  });

  testWidgets('texts written without a connection find their child', (
    tester,
  ) async {
    await start(tester);
    // Both diaries were opened before.
    for (final child in ['Sophia', 'Amelia']) {
      await tap(tester, find.text(child));
      await tap(tester, find.text('Add New Memory'));
      await back(tester);
      await back(tester);
    }
    server.offline = true;
    await write(tester, 'Sophia', 'In the train');
    await back(tester);
    await write(tester, 'Amelia', 'In the plane');
    await back(tester);
    expect(server.notes, isEmpty);
    expect(NoteDrafts.all(), hasLength(2));

    server.offline = false;
    await controller.sendDrafts();
    await tester.pump();
    expect(server.notes, {'1 $iso': 'In the train', '2 $iso': 'In the plane'});
    expect(NoteDrafts.isEmpty, isTrue);
    await stop(tester);
  });

  testWidgets('a text from before children had diaries goes to the first', (
    tester,
  ) async {
    const key = '${StorageService.keepPrefix}note::2026-11-05';
    await StorageService.write(key, {'note': 'Old app', 'base': ''});
    await start(tester);
    expect(server.notes, {'1 2026-11-05': 'Old app'});
    expect(NoteDrafts.isEmpty, isTrue);
    await stop(tester);
  });

  test('an old text never replaces a newer one of the same day', () async {
    const key = '${StorageService.keepPrefix}note::2026-11-05';
    final page = DiaryPage(1, DateTime(2026, 11, 5));
    await StorageService.write(key, {'note': 'Old app', 'base': ''});
    NoteDrafts.save(page, 'New app', base: '');
    NoteDrafts.giveToFirstChild(1);
    expect(NoteDrafts.all().single.note, 'Old app\n\nNew app');
    expect(NoteDrafts.of(page), isNotNull);
  });

  testWidgets('a text for a child that is gone does not stop the others', (
    tester,
  ) async {
    NoteDrafts.save(DiaryPage(8, today), 'Gone', base: '');
    NoteDrafts.save(DiaryPage(2, today), 'Still here', base: '');
    await start(tester);
    expect(server.notes, {'2 $iso': 'Still here'});
    await stop(tester);
  });

  testWidgets('a slow diary never lands on the page of another child', (
    tester,
  ) async {
    server.notes.addAll({'1 $iso': 'First tooth', '2 $iso': 'First step'});
    await start(tester);
    final gate = Completer<void>();
    server.slow = ('1', gate);
    controller.openDiary(1);
    await tester.pump();
    controller.openDiary(2);
    await tester.pumpAndSettle();
    gate.complete();
    await tester.pumpAndSettle();
    expect(controller.memories.single.note, 'First step');
    expect(controller.latest.values.single.note, 'First step');
    await stop(tester);
  });

  testWidgets('the week knows the written days of this child', (tester) async {
    server.notes['2 $iso'] = 'First step';
    await start(tester);
    controller.childId.value = 1;
    expect(controller.week.first.weekday, DateTime.monday);
    expect(controller.week, hasLength(7));
    final ticks = find.descendant(
      of: find.byType(WeekStrip),
      matching: find.byIcon(Icons.check_rounded),
    );
    await tap(tester, find.text('Sophia'));
    expect(ticks, findsNothing);
    await back(tester);
    await tap(tester, find.text('Amelia'));
    expect(ticks, findsOneWidget);
    await tap(tester, ticks);
    expect(find.text('First step'), findsOneWidget);
    // Emptied and deleted: the tick goes without loading again.
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await back(tester);
    await tap(tester, find.text('Delete'));
    expect(ticks, findsNothing);
    await stop(tester);
  });

  testWidgets('a heart belongs to the memory of one child', (tester) async {
    server.notes.addAll({'1 $iso': 'First tooth', '2 $iso': 'First step'});
    await start(tester);
    await tap(tester, find.text('Amelia'));
    await tap(tester, find.byTooltip('Add to favorites'));
    expect(server.hearts, {('2', iso)});
    await back(tester);
    await tap(tester, find.text('Sophia'));
    expect(controller.memories.single.isFavorite, isFalse);
    await back(tester);
    // The heart of today's inspiration is another one.
    expect(find.byTooltip('Remove from favorites'), findsNothing);
    await tap(tester, find.byTooltip('Add to favorites'));
    expect(server.hearts, {('2', iso), ('', iso)});

    await tap(tester, find.text('Favorites'));
    final cards = tester.widgetList<DayCard>(find.byType(DayCard)).toList();
    expect(
      {for (final card in cards) card.childName: card.note},
      {'Amelia': 'First step', null: 'Quote of $iso'},
    );
    await tap(tester, find.text('First step'));
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Amelia'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('a hearted inspiration of another month opens on its day', (
    tester,
  ) async {
    await start(tester);
    Get.toNamed(
      AppRoutes.dailyInspiration,
      arguments: DayModel(date: DateTime(2026, 3, 10), quote: 'Quote'),
    );
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final pages = Get.find<DailyInspirationController>();
    expect(find.byType(DailyInspirationView), findsOneWidget);
    expect(pages.items[pages.currentIndex.value].date, DateTime(2026, 3, 10));
    expect(pages.pageController.page, pages.currentIndex.value);
    await stop(tester);
  });

  testWidgets('the menu changes and removes the child', (tester) async {
    server.notes['1 $iso'] = 'First tooth';
    await start(tester);
    await tap(tester, find.text('Sophia'));
    await tap(tester, find.byTooltip('More options'));
    await tap(tester, find.text('Edit Sophia'));
    expect(find.byType(ChildInfoView), findsOneWidget);
    await back(tester);
    expect(find.byType(MemoriesView), findsOneWidget);

    await tap(tester, find.byTooltip('More options'));
    await tap(tester, find.text('Remove Sophia'));
    expect(find.textContaining('1 memory'), findsOneWidget);
    await tap(tester, find.text('Remove'));
    // The diary is gone, so Home is there again.
    expect(find.byType(MemoriesView), findsNothing);
    expect(find.text('My Children'), findsOneWidget);
    expect(find.text('Sophia'), findsNothing);
    expect(server.children, hasLength(1));
    await stop(tester);
  });

  testWidgets('a new child opens an empty diary', (tester) async {
    server.children.clear();
    await start(tester);
    expect(find.text('Manage'), findsNothing);
    await tap(tester, find.text('Add Child'));
    await tester.enterText(find.byType(TextField), 'Leo');
    await tap(tester, find.text('Save'));
    expect(find.byType(ChildInfoView), findsNothing);
    expect(find.byType(MemoriesView), findsOneWidget);
    expect(find.text('Leo'), findsOneWidget);
    await back(tester);
    expect(find.text('My Children'), findsOneWidget);
    expect(find.text('Leo'), findsOneWidget);
    await stop(tester);
  });

  for (final (size, textSize) in const [
    (Size(412, 915), 1.0),
    (Size(320, 568), 1.0),
    (Size(360, 740), 2.0),
    (Size(1024, 1366), 1.0),
  ]) {
    for (final language in ['en', 'es']) {
      testWidgets('the diary fits ${size.width.toInt()} wide, text $textSize, '
          '$language', (tester) async {
        server.children.first['name'] = 'Maximiliana Alejandra de la Cruz';
        final words = 'Learned a new word today and says it all day. ' * 3;
        for (var day = 1; day <= today.day; day++) {
          final date = DateTime(today.year, today.month, day);
          server.notes['1 ${AppDate.iso(date)}'] = words;
        }
        await start(tester, size: size, textSize: textSize, language: language);
        await tap(tester, find.text('Maximiliana Alejandra de la Cruz'));
        final add = find.text(
          language == 'en' ? 'Add New Memory' : 'Añadir recuerdo',
        );
        for (final look
            in language == 'en'
                ? ['Show as list', 'Show as grid']
                : ['Ver en lista', 'Ver en cuadrícula']) {
          await tap(tester, find.byTooltip(look));
          expect(tester.takeException(), isNull);
          // The last memory can be scrolled out from under the button.
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -20000),
          );
          await tester.pumpAndSettle();
          expect(
            tester.getRect(find.byType(DayCard).last).bottom,
            lessThan(tester.getRect(add).top),
          );
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, 20000),
          );
          await tester.pumpAndSettle();
        }
        await tap(tester, find.text(AppDate.monthTitle(today)).first);
        expect(tester.takeException(), isNull);
        await stop(tester);
      });
    }
  }

  testWidgets('the list look is remembered', (tester) async {
    await start(tester);
    await tap(tester, find.text('Sophia'));
    await tap(tester, find.byTooltip('Show as list'));
    await stop(tester);
    Get.reset();
    await start(tester);
    expect(controller.asList.value, isTrue);
    await stop(tester);
  });
}
