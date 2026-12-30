import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:anamarjorie/core/bindings/app_bindings.dart';
import 'package:anamarjorie/core/constants/language_controller.dart';
import 'package:anamarjorie/core/constants/strings/strings_base.dart';
import 'package:anamarjorie/core/services/api/services/api_cache.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/themes/themes.dart';
import 'package:anamarjorie/core/widgets/feature/pull_to_refresh.dart';
import 'package:anamarjorie/features/auth/models/user_model.dart';
import 'package:anamarjorie/features/base_screen/controllers/base_screen_controller.dart';
import 'package:anamarjorie/features/gallery/controllers/gallery_controller.dart';
import 'package:anamarjorie/features/gallery/views/gallery_view.dart';
import 'package:anamarjorie/features/gallery/widgets/gallery_tile.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/services/video_still.dart';
import 'package:anamarjorie/features/memories/widgets/audio_player_tile.dart';
import 'package:anamarjorie/features/memories/widgets/photo_viewer.dart';
import 'package:anamarjorie/features/memories/widgets/video_player_page.dart';
import 'package:anamarjorie/features/more/controllers/more_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Answers like diary/gallery.py in the backend, in portions of [page].
class _Server {
  static const page = 9;
  final files = <Map<String, Object?>>[];
  final asked = <String>[];
  bool online = true;
  Completer<void>? wait;
  int _id = 0;

  void add(
    int child,
    String date,
    String kind, {
    int count = 1,
    String note = '',
    bool heart = false,
    double? seconds,
  }) {
    for (var i = 0; i < count; i++) {
      files.add({
        'id': ++_id,
        'kind': kind,
        'url': '',
        'seconds': seconds,
        'child_id': child,
        'date': date,
        'note': note,
        'heart': heart,
      });
    }
  }

  Future<http.Response> answer(http.Request request) async {
    if (request.url.path != '/gallery') return http.Response('{}', 404);
    asked.add(request.url.query);
    final query = request.url.queryParameters;
    final found = [
      for (final file in files)
        if ((query['child'] ?? '${file['child_id']}') == '${file['child_id']}')
          if ((query['kind'] ?? file['kind']) == file['kind'])
            if (query['favorites'] == null || file['heart'] == true)
              if ('${file['note']}'.contains(query['search'] ?? '')) file,
    ]..sort((a, b) => '${b['date']}'.compareTo('${a['date']}'));
    await wait?.future;
    if (!online) throw const SocketException('offline');
    String monthOf(Map<String, Object?> file) =>
        '${file['date']}'.substring(0, 7);
    final months = <String, int>{};
    for (final file in found) {
      months.update(monthOf(file), (n) => n + 1, ifAbsent: () => 1);
    }
    final month = query['month'] ?? months.keys.firstOrNull;
    final offset = int.parse(query['offset'] ?? '0');
    final items = [
      for (final file in found)
        if (monthOf(file) == month) file,
    ];
    return http.Response(
      jsonEncode({
        'success': true,
        'data': {
          'months': [
            for (final MapEntry(:key, :value) in months.entries)
              {'month': key, 'count': value},
          ],
          'month': month,
          'items': items.skip(offset).take(page).toList(),
          'more': items.length > offset + page,
        },
      }),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }
}

class _More extends MoreController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _Memories extends MemoriesController {
  final opened = <(int?, DateTime?)>[];

  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  void openMemoryDetail({EntryModel? entry, DateTime? date, int? childId}) =>
      opened.add((childId, date));
}

UserModel _family(int count) => UserModel(
  id: 1,
  fullName: 'Ana',
  email: 'a@e.c',
  children: [
    for (var id = 1; id <= count; id++)
      ChildModel(id: id, name: ['Sophia', 'Amelia', 'Leo', 'Noa'][id - 1]),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('gallery_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    await GetStorage.init();
    await ApiCache.init();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  late _Server server;
  late _Memories memories;
  late MoreController account;
  late GalleryController gallery;

  setUp(() async {
    await GetStorage().erase();
    await ApiCache.clear();
    server = _Server();
  });
  tearDown(Get.reset);

  GalleryController create({int children = 2}) {
    Get.put(
      ApiServices(
        baseUrl: 'http://test.local',
        httpClient: MockClient(server.answer),
      ),
    );
    Get.put(LanguageController());
    account = Get.put<MoreController>(_More())..user.value = _family(children);
    memories = Get.put<MemoriesController>(_Memories()) as _Memories;
    return gallery = Get.put(GalleryController());
  }

  Future<void> settled() => Future<void>.delayed(Duration.zero);

  List<Object?> ids(String month) => [
    for (final item in gallery.itemsOf(month)?.list ?? const []) item.media.id,
  ];

  group('controller', () {
    test('the newest month is open, the others load when opened', () async {
      server
        ..add(1, '2026-12-20', 'photo', count: 3)
        ..add(2, '2026-11-02', 'audio', count: 2);
      create();
      await settled();
      expect(
        [for (final m in gallery.months) (m.key, m.count)],
        [('2026-12', 3), ('2026-11', 2)],
      );
      expect(gallery.months.first.title, 'December 2026');
      expect(gallery.openMonths, {'2026-12'});
      expect(ids('2026-12'), [1, 2, 3]);
      expect(gallery.itemsOf('2026-11'), isNull);
      gallery.toggleMonth('2026-11');
      await settled();
      expect(ids('2026-11'), [4, 5]);
      // Closed and opened again: nothing is asked again.
      final asked = server.asked.length;
      gallery
        ..toggleMonth('2026-12')
        ..toggleMonth('2026-12');
      await settled();
      expect(server.asked, hasLength(asked));
      expect(gallery.openMonths, {'2026-12', '2026-11'});
    });

    test(
      'more files that could not be loaded can be asked for again',
      () async {
        server.add(1, '2026-12-20', 'photo', count: 20);
        create();
        await settled();
        server.online = false;
        await gallery.loadMore('2026-12');
        expect(gallery.failedMore, {'2026-12'});
        expect(ids('2026-12'), hasLength(9));
        server.online = true;
        await gallery.loadMore('2026-12');
        expect(gallery.failedMore, isEmpty);
        expect(ids('2026-12'), hasLength(18));
      },
    );

    test('the back button closes the search before anything else', () async {
      create();
      await settled();
      expect(gallery.closeSearchOnBack(), isFalse);
      gallery.isSearching.value = true;
      expect(gallery.closeSearchOnBack(), isTrue);
      expect(gallery.isSearching.value, isFalse);
    });

    test('a long month comes in portions, each file once', () async {
      server.add(1, '2026-12-20', 'photo', count: 20);
      create();
      await settled();
      expect(ids('2026-12'), hasLength(9));
      // Asked twice at the same time: one request.
      unawaited(gallery.loadMore('2026-12'));
      await gallery.loadMore('2026-12');
      await settled();
      expect(ids('2026-12'), [for (var i = 1; i <= 18; i++) i]);
      // One was added on top meanwhile, so the next portion starts one earlier.
      server.add(1, '2026-12-31', 'photo');
      await gallery.loadMore('2026-12');
      expect(ids('2026-12'), [for (var i = 1; i <= 20; i++) i]);
      expect(gallery.itemsOf('2026-12')!.hasMore, isFalse);

      // After a refresh there are as many as before, with the new one.
      await gallery.load();
      expect(ids('2026-12').first, 21);
      expect(ids('2026-12'), hasLength(21));
    });

    test('a refresh keeps what is open and what was closed', () async {
      server
        ..add(1, '2026-12-20', 'photo')
        ..add(1, '2026-11-02', 'photo');
      create();
      await settled();
      gallery
        ..toggleMonth('2026-11')
        ..toggleMonth('2026-12');
      await settled();
      server.add(1, '2026-11-03', 'photo');
      memories.savedCount.value++;
      await settled();
      expect(gallery.openMonths, {'2026-11'});
      expect(ids('2026-11'), [3, 2]);
      // The first file of a new month opens it.
      server.add(1, '2027-01-01', 'photo');
      await gallery.load();
      expect(gallery.openMonths, {'2027-01', '2026-11'});
      // A month whose last file was removed is gone.
      server.files.removeWhere((file) => '${file['date']}'.contains('-11-'));
      await gallery.load();
      expect([for (final m in gallery.months) m.key], ['2027-01', '2026-12']);
      expect(gallery.openMonths, {'2027-01'});
    });

    test('child, kind and favorites go to the server', () async {
      server
        ..add(1, '2026-12-20', 'photo', heart: true)
        ..add(2, '2026-12-21', 'video')
        ..add(2, '2026-11-02', 'photo');
      create();
      await settled();
      gallery.showChild(2);
      await settled();
      expect(ids('2026-12'), [2]);
      gallery.showKind('photo');
      await settled();
      expect([for (final m in gallery.months) m.key], ['2026-11']);
      expect(ids('2026-11'), [3]);
      gallery.showOnlyFavorites(true);
      await settled();
      expect(gallery.months, isEmpty);
      expect(server.asked.last, 'child=2&kind=photo&favorites=1');
      gallery
        ..showEverything()
        ..showChild(null);
      await settled();
      expect(server.asked.last, '');
      expect(gallery.months, hasLength(2));
    });

    test('only the answer to the last choice counts', () async {
      server
        ..add(1, '2026-12-20', 'photo')
        ..add(1, '2026-12-20', 'video');
      create();
      await settled();
      final slow = server.wait = Completer<void>();
      gallery.showKind('photo');
      await settled();
      server.wait = null;
      gallery.showKind('video');
      await settled();
      slow.complete();
      await settled();
      expect(ids('2026-12'), [2]);
      expect(gallery.isLoading.value, isFalse);
    });

    test('the chosen child is remembered until it is removed', () async {
      server
        ..add(1, '2026-12-20', 'photo')
        ..add(2, '2026-12-20', 'photo');
      create();
      await settled();
      gallery.showChild(2);
      await settled();
      await Get.delete<GalleryController>(force: true);
      gallery = Get.put(GalleryController());
      await settled();
      expect((gallery.childId.value, server.asked.last), (2, 'child=2'));
      account.user.value = _family(1);
      await settled();
      expect((gallery.childId.value, server.asked.last), (null, ''));
      expect(GetStorage().read<int>('gallery_child'), isNull);
    });

    test('without a connection it shows what was loaded before', () async {
      server
        ..add(1, '2026-12-20', 'photo')
        ..add(1, '2026-11-02', 'photo')
        ..add(1, '2026-10-02', 'photo');
      create();
      await settled();
      gallery.toggleMonth('2026-11');
      await settled();
      server.online = false;
      await Get.delete<GalleryController>(force: true);
      gallery = Get.put(GalleryController());
      await settled();
      expect(gallery.loadFailed.value, isFalse);
      expect(ids('2026-12'), [1]);
      gallery.toggleMonth('2026-11');
      await settled();
      expect(ids('2026-11'), [2]);
      gallery.toggleMonth('2026-10');
      await settled();
      expect(gallery.failedMonths, {'2026-10'});
      server.online = true;
      gallery.retryMonth('2026-10');
      await settled();
      expect(ids('2026-10'), [3]);
      expect(gallery.failedMonths, isEmpty);
    });
  });

  group('page', () {
    Future<void> show(
      WidgetTester tester, {
      int children = 2,
      Size size = const Size(393, 852),
      double textScale = 1,
      String language = 'en',
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      // Loading pictures would shimmer forever here.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      VideoStill.testLoader = (_) async => null;
      addTearDown(() => VideoStill.testLoader = null);
      create(children: children);
      StringsBase.code = language;
      addTearDown(() => StringsBase.code = 'en');
      await tester.pumpWidget(
        GetMaterialApp(
          theme: appTheme,
          home: const Scaffold(body: GalleryView()),
        ),
      );
      await tester.pumpAndSettle();
    }

    final tiles = find.byType(GalleryTile);

    testWidgets('months, kinds and lengths as in the client’s picture', (
      tester,
    ) async {
      server
        ..add(1, '2026-12-24', 'photo')
        ..add(1, '2026-12-23', 'video', seconds: 24.4)
        ..add(2, '2026-12-22', 'audio', seconds: 36)
        ..add(2, '2026-11-02', 'photo');
      await show(tester);
      for (final text in [
        'Gallery',
        'All Media',
        'Photos',
        'Videos',
        'Audio',
        'Sophia',
        'Amelia',
        'All Children',
        'December 2026',
        '3 items',
        'November 2026',
        '1 item',
        '0:24',
        '0:36',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      // Three in a row.
      expect(tiles, findsNWidgets(3));
      expect({
        for (var i = 0; i < 3; i++) tester.getTopLeft(tiles.at(i)).dy,
      }, hasLength(1));
      await tester.tap(find.text('December 2026'));
      await tester.pumpAndSettle();
      expect(tiles, findsNothing);
      await tester.tap(find.text('November 2026'));
      await tester.pumpAndSettle();
      expect(tiles, findsOneWidget);
      await tester.tap(find.text('Videos'));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsNothing);
      expect(find.text('0:24'), findsOneWidget);
      await tester.tap(find.text('Amelia'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing found.'), findsOneWidget);
      await tester.tap(find.text('Show everything'));
      await tester.pumpAndSettle();
      expect(find.text('0:36'), findsOneWidget);
      expect(find.text('0:24'), findsNothing);
    });

    testWidgets('search waits for a pause and goes with the field', (
      tester,
    ) async {
      server
        ..add(1, '2026-12-24', 'photo', note: 'First steps')
        ..add(1, '2026-12-23', 'photo');
      await show(tester);
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      final asked = server.asked.length;
      for (final typed in ['F', 'Fir', 'First']) {
        await tester.enterText(find.byType(TextField), typed);
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(server.asked, hasLength(asked));
      await tester.pump(GalleryController.searchDelay);
      await tester.pumpAndSettle();
      expect(server.asked.skip(asked), ['search=First']);
      expect(tiles, findsOneWidget);
      await tester.tap(find.byTooltip('Close search'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(tiles, findsNWidgets(2));
    });

    testWidgets('the filter goes to a month far down and shows only hearts', (
      tester,
    ) async {
      for (var month = 12; month > 0; month--) {
        server.add(
          1,
          '2026-${'$month'.padLeft(2, '0')}-10',
          'photo',
          count: 9,
          heart: month == 3,
        );
      }
      await show(tester);
      for (final month in ['November 2026', 'October 2026']) {
        await tester.ensureVisible(find.text(month));
        await tester.tap(find.text(month));
        await tester.pumpAndSettle();
      }
      Future<void> openFilter() async {
        gallery; // The buttons are at the top of the page.
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 5000));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Filter'));
        await tester.pumpAndSettle();
      }

      await openFilter();
      final february = find.widgetWithText(ListTile, 'February 2026');
      await tester.scrollUntilVisible(
        february,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(february);
      await tester.pumpAndSettle();
      expect(gallery.openMonths, {'2026-02'});
      expect(tiles, findsWidgets);
      final header = tester.getRect(find.text('February 2026'));
      expect(header.top, greaterThanOrEqualTo(0));
      expect(header.bottom, lessThan(852));

      await openFilter();
      await tester.tap(find.text('Only favorites'));
      await tester.pumpAndSettle();
      expect(server.asked.last, 'favorites=1');
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      expect(find.text('March 2026'), findsOneWidget);
      expect(find.text('December 2026'), findsNothing);
    });

    testWidgets('scrolling down loads the rest, and the month stays in view', (
      tester,
    ) async {
      server
        ..add(1, '2026-12-24', 'photo', count: 60)
        ..add(1, '2026-11-24', 'photo');
      await show(tester);
      for (var i = 0; i < 40; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
        await tester.pumpAndSettle();
      }
      expect(ids('2026-12'), hasLength(60));
      expect(find.text('November 2026'), findsOneWidget);
      // Back into the middle: its name is at the top, and closes it from there.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 900));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('December 2026')).dy, lessThan(40));
      await tester.tap(find.text('December 2026'));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);
      expect(tiles, findsNothing);
    });

    testWidgets('a photo opens with the next ones beside it', (tester) async {
      server
        ..add(1, '2026-12-24', 'photo')
        ..add(1, '2026-12-23', 'video')
        ..add(2, '2026-12-22', 'photo');
      await show(tester);
      await tester.tap(tiles.first);
      await tester.pumpAndSettle();
      final viewer = find.byType(PhotoViewer);
      Finder inViewer(String text) =>
          find.descendant(of: viewer, matching: find.text(text));
      expect(inViewer('Sophia'), findsOneWidget);
      expect(inViewer('24 December, 2026'), findsOneWidget);
      // The video between them is not a photo.
      await tester.drag(viewer, const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(inViewer('Amelia'), findsOneWidget);
      expect(inViewer('22 December, 2026'), findsOneWidget);
      await tester.tap(find.text('Open memory'));
      await tester.pumpAndSettle();
      expect(viewer, findsNothing);
      expect(memories.opened, [(2, DateTime(2026, 12, 22))]);
    });

    testWidgets('two fingers zoom, and a move then stays on the photo', (
      tester,
    ) async {
      server.add(1, '2026-12-24', 'photo', count: 2);
      await show(tester);
      await tester.tap(tiles.first);
      await tester.pumpAndSettle();
      final viewer = find.byType(PhotoViewer);
      final middle = tester.getCenter(viewer);
      final left = await tester.startGesture(middle - const Offset(20, 0));
      final right = await tester.startGesture(middle + const Offset(20, 0));
      await tester.pump();
      for (var i = 0; i < 10; i++) {
        await left.moveBy(const Offset(-10, 0));
        await right.moveBy(const Offset(10, 0));
        await tester.pump();
      }
      await left.up();
      await right.up();
      await tester.pumpAndSettle();
      double zoom() => tester
          .widget<InteractiveViewer>(find.byType(InteractiveViewer).first)
          .transformationController!
          .value
          .getMaxScaleOnAxis();
      expect(zoom(), greaterThan(1.5));
      double page() =>
          tester.widget<PageView>(find.byType(PageView)).controller!.page!;
      await tester.drag(viewer, const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(page(), 0);
    });

    testWidgets('a video and a recording open their players', (tester) async {
      server
        ..add(1, '2026-12-24', 'video')
        ..add(1, '2026-12-23', 'audio', seconds: 36);
      await show(tester);
      await tester.tap(tiles.last);
      await tester.pumpAndSettle();
      expect(find.byType(AudioPlayerTile), findsOneWidget);
      await tester.tap(find.text('Open memory'));
      await tester.pumpAndSettle();
      expect(memories.opened, [(1, DateTime(2026, 12, 23))]);
      await tester.tap(tiles.first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(VideoPlayerPage), findsOneWidget);
      await tester.tap(find.text('Open memory'));
      await tester.pumpAndSettle();
      expect(memories.opened.last, (1, DateTime(2026, 12, 24)));
    });

    testWidgets('nothing yet, and a problem that can be tried again', (
      tester,
    ) async {
      await show(tester, children: 0);
      expect(find.textContaining('Nothing here yet.'), findsOneWidget);
      expect(find.text('All Children'), findsNothing);
      server.online = false;
      await ApiCache.clear();
      await gallery.load();
      await tester.pumpAndSettle();
      expect(find.text('Could not load your gallery.'), findsOneWidget);
      server
        ..online = true
        ..add(1, '2026-12-24', 'photo');
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(tiles, findsOneWidget);
      // A refresh that fails keeps what is there.
      server.online = false;
      await ApiCache.clear();
      await gallery.load();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshError), findsOneWidget);
      expect(tiles, findsOneWidget);
    });

    for (final (size, scale, language, children) in const [
      (Size(320, 568), 1.6, 'es', 4),
      (Size(360, 740), 2.0, 'en', 2),
      (Size(820, 1180), 1.0, 'en', 4),
    ]) {
      testWidgets('fits $size, text $scale, $language', (tester) async {
        server
          ..add(1, '2026-12-24', 'photo', count: 4)
          ..add(1, '2026-12-23', 'video', seconds: 170)
          ..add(1, '2026-12-22', 'audio', seconds: 600);
        await show(
          tester,
          size: size,
          textScale: scale,
          language: language,
          children: children,
        );
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -260));
        await tester.pumpAndSettle();
        expect(tiles, findsWidgets);
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 900));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byTooltip(language == 'es' ? 'Filtrar' : 'Filter'),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  test('opening the tab asks again: hearts change on other pages', () async {
    server.add(1, '2026-12-20', 'photo');
    create();
    AppBindings.init();
    await settled();
    final tabs = BaseScreenController();
    final asked = server.asked.length;
    tabs.selectTab(BaseScreenController.galleryTab);
    await settled();
    expect(server.asked, hasLength(asked + 1));
    tabs.selectTab(BaseScreenController.galleryTab);
    await settled();
    expect(server.asked, hasLength(asked + 1));
  });
}
