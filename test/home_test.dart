import 'dart:async';
import 'dart:io';

import 'package:anamarjorie/core/constants/language_controller.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/util/app_date.dart';
import 'package:anamarjorie/core/widgets/image/app_network_image.dart';
import 'package:anamarjorie/features/auth/models/user_model.dart';
import 'package:anamarjorie/features/favorite/data/favorite_api.dart';
import 'package:anamarjorie/features/home/controllers/home_controller.dart';
import 'package:anamarjorie/features/home/data/home_api.dart';
import 'package:anamarjorie/features/home/models/home_model.dart';
import 'package:anamarjorie/features/home/views/home_view.dart';
import 'package:anamarjorie/features/home/widgets/home_memory_card.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/data/memories_api.dart';
import 'package:anamarjorie/features/memories/data/note_drafts.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/more/controllers/more_controller.dart';
import 'package:anamarjorie/features/more/data/more_api.dart';
import 'package:anamarjorie/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:visibility_detector/visibility_detector.dart';

class _HomeApi extends HomeApi {
  _HomeApi(super.api);
  final requests = <Completer<HomeModel>>[];
  List<EntryModel> latest = const [];
  bool latestFails = false;

  @override
  Future<List<EntryModel>> fetchLatest() async =>
      latestFails ? throw Exception('offline') : latest;

  @override
  Future<HomeModel> fetchHome({bool silent = true}) {
    requests.add(Completer<HomeModel>());
    return requests.last.future;
  }
}

class _FavoriteApi extends FavoriteApi {
  _FavoriteApi(super.api);
  final calls = <(DateTime, bool)>[];
  bool fail = false;

  @override
  Future<void> setFavorite(DateTime date, bool favorite) async {
    calls.add((date, favorite));
    if (fail) throw Exception('offline');
  }
}

class _MoreApi extends MoreApi {
  _MoreApi(super.api);

  @override
  Future<UserModel> fetchMe({bool silent = true}) async =>
      UserModel.fromJson(const {'full_name': 'Test Mom'});
}

class _MemoriesApi extends MemoriesApi {
  _MemoriesApi(super.api);

  @override
  Future<List<EntryModel>> fetchMonth(
    DateTime month, {
    bool silent = true,
  }) async => const [];
}

class _Memories extends MemoriesController {
  _Memories({super.api});
  EntryModel? opened;

  @override
  void openMemoryDetail({EntryModel? entry, DateTime? date}) => opened = entry;
}

HomeModel _home(String title, {int memories = 0, bool hearts = true}) =>
    HomeModel.fromJson({
      'feature_card': {
        'title': title,
        'daily_inspiration': 'Be here now',
        'date': '2026-12-23',
      },
      'memories': [
        for (var i = 1; i <= memories; i++)
          {
            'id': i,
            'date': '2026-12-0$i',
            'note': i == 2 ? '' : 'Note $i',
            'background_image': 'http://test.local/bg$i.png',
            if (hearts) 'is_favorite': i == 1,
          },
      ],
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _HomeApi api;
  late _Memories memories;
  late HomeController controller;
  late _FavoriteApi favorites;

  setUpAll(() async {
    // GetStorage needs a documents directory; point it at a temp folder.
    final dir = await Directory.systemTemp.createTemp('anamarjorie_home');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => dir.path,
        );
    await GetStorage.init();
  });

  setUp(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    final services = Get.put(ApiServices(baseUrl: 'http://test.local'));
    Get.put(LanguageController());
    memories = _Memories(api: _MemoriesApi(services));
    Get.put<MemoriesController>(memories);
    api = _HomeApi(services);
    favorites = _FavoriteApi(services);
    controller = HomeController(
      homeApi: api,
      moreApi: _MoreApi(services),
      favoriteApi: favorites,
    );
  });
  tearDown(() => Get.reset());

  test('missing fields never break parsing', () {
    final home = HomeModel.fromJson(const {});
    expect(home.featureCard.title, '');
    expect(home.memories, isEmpty);
  });

  test('saving reloads home, and the latest answer wins', () async {
    Get.put(controller);
    expect(api.requests, hasLength(1));
    memories.savedCount.value++;
    await pumpEventQueue();
    expect(api.requests, hasLength(2));
    api.requests[1].complete(_home('New', memories: 1));
    await pumpEventQueue();
    api.requests[0].complete(_home('Old'));
    await pumpEventQueue();
    expect(controller.featureCard.value?.title, 'New');
    expect(controller.memories, hasLength(1));
  });

  test('changing the language reloads home', () async {
    Get.put(controller);
    api.requests[0].complete(_home('Daily Inspiration'));
    await pumpEventQueue();
    Get.find<LanguageController>().code.value = 'es';
    await pumpEventQueue();
    expect(api.requests, hasLength(2));
    api.requests[1].complete(_home('Inspiración del día'));
    await pumpEventQueue();
    expect(controller.featureCard.value?.title, 'Inspiración del día');
  });

  test('the heart updates at once and rolls back on failure', () async {
    Get.put(controller);
    api.requests[0].complete(_home('Title', memories: 2));
    await pumpEventQueue();
    bool? heart(int i) => controller.memories[i].isFavorite;
    expect([heart(0), heart(1)], [true, false]);

    final saving = controller.toggleFavorite(controller.memories[1]);
    expect(heart(1), isTrue);
    await saving;
    expect(heart(1), isTrue);
    expect(favorites.calls, [(DateTime(2026, 12, 2), true)]);

    favorites.fail = true;
    await controller.toggleFavorite(controller.memories[0]);
    expect(heart(0), isTrue);

    // Hearted on another page.
    controller.setFavoriteFlag(DateTime(2026, 12, 1), false);
    expect(heart(0), isFalse);
  });

  test('no hearts until the server sends them', () {
    final memory = _home('Title', memories: 1, hearts: false).memories.single;
    expect(memory.isFavorite, isNull);
  });

  test('the week runs from Monday and knows the written days', () async {
    final today = AppDate.today();
    api.latest = [
      EntryModel(id: 1, date: today, note: 'Today'),
      EntryModel(
        id: 2,
        date: DateTime(2026, 12),
        media: const [MediaModel(id: 1, kind: 'photo', url: '')],
      ),
    ];
    Get.put(controller);
    api.requests[0].complete(_home('Title', memories: 1));
    await pumpEventQueue();
    final week = controller.week;
    expect(week, hasLength(7));
    expect(week.first.weekday, DateTime.monday);
    expect(week.any((day) => AppDate.sameDay(day, today)), isTrue);
    expect(controller.isWritten(today), isTrue);
    expect(controller.isWritten(DateTime(2020)), isFalse);
    // A card opens with the files that are already known.
    controller.openMemory(0);
    expect(memories.opened?.media, hasLength(1));
  });

  test('a problem with the last memories never hides the page', () async {
    api.latestFails = true;
    Get.put(controller);
    api.requests[0].complete(_home('Title', memories: 2));
    await pumpEventQueue();
    expect(controller.homeFailed.value, isFalse);
    expect(controller.memories, hasLength(2));
  });

  test('cards show what was typed last, also over an older copy', () async {
    final day = DateTime(2026, 12);
    // The copy is older than the text the draft started from.
    NoteDrafts.save(day, 'Note 1 and more', base: 'Note 1 and');
    NoteDrafts.save(DateTime(2026, 12, 20), 'New page', base: '');
    addTearDown(NoteDrafts.clear);
    Get.put(controller);
    api.requests[0].complete(_home('Title', memories: 1));
    await pumpEventQueue();
    expect(controller.memories.map((m) => m.note), [
      'New page',
      'Note 1 and more',
    ]);
    expect(controller.isWritten(DateTime(2026, 12, 20)), isTrue);
  });

  test('a name changed in Profile is greeted right away', () async {
    final more = Get.put(
      MoreController(api: _MoreApi(Get.find<ApiServices>())),
    );
    Get.put(controller);
    await pumpEventQueue();
    expect(controller.userName.value, 'Test Mom');
    more.userName.value = 'Ana Maria';
    await pumpEventQueue();
    expect(controller.userName.value, 'Ana Maria');
  });

  test('the heart of today works without a memory', () async {
    Get.put(controller);
    api.requests[0].complete(_home('Title'));
    await pumpEventQueue();
    await controller.toggleTodayFavorite();
    expect(controller.todayFavorite.value, isTrue);
    expect(favorites.calls, [(AppDate.today(), true)]);
    favorites.fail = true;
    await controller.toggleTodayFavorite();
    expect(controller.todayFavorite.value, isTrue);
  });

  test('a failed refresh keeps the shown data', () async {
    Get.put(controller);
    api.requests[0].complete(_home('Title', memories: 4));
    await pumpEventQueue();
    final refresh = controller.refreshHome();
    api.requests[1].completeError(Exception('offline'));
    await refresh;
    expect(controller.homeFailed.value, isTrue);
    expect(controller.isLoading.value, isFalse);
    expect(controller.memories, hasLength(4));
  });

  for (final size in const [Size(412, 915), Size(320, 640)]) {
    testWidgets('shows the server data on a ${size.width.toInt()} wide phone', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Get.lazyPut(() => MoreController());
      Get.put(controller);
      api.requests[0].complete(_home('Server title', memories: 4));
      await tester.pumpWidget(
        const GetMaterialApp(home: Scaffold(body: HomeView())),
      );
      await tester.pump();

      expect(find.text('Server title'), findsOneWidget);
      expect(find.text('Be here now'), findsOneWidget);
      expect(find.byType(HomeMemoryCard), findsNWidgets(4));
      expect(find.text('Note 1'), findsOneWidget);
      expect(find.text('Dec\nTue'), findsOneWidget);
      expect(find.text('Dec\nWed'), findsOneWidget);
      final urls = tester
          .widgetList<AppNetworkImage>(find.byType(AppNetworkImage))
          .map((image) => image.url);
      expect(find.image(const AssetImage('assets/Daily1.png')), findsOneWidget);
      // Every card shows its own day's background, never a shared bundled one.
      expect(
        urls,
        containsAll([
          for (var i = 1; i <= 4; i++) 'http://test.local/bg$i.png',
        ]),
      );
      expect(
        find.image(const AssetImage('assets/memoryBackground.png')),
        findsNothing,
      );

      await tester.ensureVisible(find.text('Note 1'));
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(HomeMemoryCard),
          matching: find.byIcon(Icons.favorite_rounded),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Note 1'));
      expect(memories.opened?.note, 'Note 1');
      expect(memories.opened?.date, DateTime(2026, 12, 1));
      expect(memories.opened?.backgroundUrl, 'http://test.local/bg1.png');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('the banner opens the inspiration with today’s quote along', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Get.lazyPut(() => MoreController());
    Get.put(controller);
    api.requests[0].complete(_home('Title'));
    Object? handedOver;
    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: '/',
        getPages: [
          GetPage(
            name: '/',
            page: () => const Scaffold(body: HomeView()),
          ),
          GetPage(
            name: AppRoutes.dailyInspiration,
            page: () {
              handedOver = Get.arguments;
              return const Text('Inspiration');
            },
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Be here now'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Inspiration'), findsOneWidget);
    expect((handedOver! as DayModel).quote, 'Be here now');
    expect((handedOver! as DayModel).date, controller.today);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
