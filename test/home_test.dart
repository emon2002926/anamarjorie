import 'dart:async';
import 'dart:io';

import 'package:anamarjorie/core/constants/language_controller.dart';
import 'package:anamarjorie/core/constants/strings/strings_base.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/util/app_date.dart';
import 'package:anamarjorie/features/auth/models/plan_model.dart';
import 'package:anamarjorie/features/auth/models/user_model.dart';
import 'package:anamarjorie/features/favorite/data/favorite_api.dart';
import 'package:anamarjorie/features/home/controllers/home_controller.dart';
import 'package:anamarjorie/features/home/data/home_api.dart';
import 'package:anamarjorie/features/home/models/feature_card_model.dart';
import 'package:anamarjorie/features/home/views/home_view.dart';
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
  final requests = <Completer<FeatureCardModel>>[];
  List<EntryModel> latest = const [];
  bool latestFails = false;

  @override
  Future<List<EntryModel>> fetchLatest() async =>
      latestFails ? throw Exception('offline') : latest;

  @override
  Future<FeatureCardModel> fetchFeatureCard({bool silent = true}) {
    requests.add(Completer<FeatureCardModel>());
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
  _MoreApi(super.api, [this.account = const {}]);
  final Map<String, Object?> account;

  @override
  Future<UserModel> fetchMe({bool silent = true}) async =>
      UserModel.fromJson({'full_name': 'Test Mom', ...account});

  @override
  Future<List<PlanModel>> fetchPlans() async => const [];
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
}

FeatureCardModel _home(String title) => FeatureCardModel.fromJson({
  'title': title,
  'daily_inspiration': 'Be here now',
  'date': '2026-12-23',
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
    final card = FeatureCardModel.fromJson(const {});
    expect(card.title, '');
    expect(card.date, AppDate.today());
  });

  test('saving reloads home, and the latest answer wins', () async {
    Get.put(controller);
    expect(api.requests, hasLength(1));
    memories.savedCount.value++;
    await pumpEventQueue();
    expect(api.requests, hasLength(2));
    api.requests[1].complete(_home('New'));
    await pumpEventQueue();
    api.requests[0].complete(_home('Old'));
    await pumpEventQueue();
    expect(controller.featureCard.value?.title, 'New');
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
    api.requests[0].complete(_home('Title'));
    await pumpEventQueue();
    final week = controller.week;
    expect(week, hasLength(7));
    expect(week.first.weekday, DateTime.monday);
    expect(week.any((day) => AppDate.sameDay(day, today)), isTrue);
    expect(controller.isWritten(today), isTrue);
    expect(controller.isWritten(DateTime(2020)), isFalse);
  });

  test('a problem with the last memories never hides the page', () async {
    api.latestFails = true;
    Get.put(controller);
    api.requests[0].complete(_home('Title'));
    await pumpEventQueue();
    expect(controller.homeFailed.value, isFalse);
  });

  test('a text still on this phone counts as written', () async {
    final day = DateTime(2026, 12, 20);
    NoteDrafts.save(day, 'New page', base: '');
    addTearDown(NoteDrafts.clear);
    Get.put(controller);
    expect(controller.isWritten(day), isTrue);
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
    api.requests[0].complete(_home('Title'));
    await pumpEventQueue();
    final refresh = controller.refreshHome();
    api.requests[1].completeError(Exception('offline'));
    await refresh;
    expect(controller.homeFailed.value, isTrue);
    expect(controller.isLoading.value, isFalse);
    expect(controller.featureCard.value?.title, 'Title');
  });

  Future<MoreController> show(
    WidgetTester tester, {
    Map<String, Object?> account = const {},
    Size size = const Size(412, 915),
    double textSize = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textSize;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
    final services = Get.find<ApiServices>();
    final more = Get.put(MoreController(api: _MoreApi(services, account)));
    controller = Get.put(
      HomeController(
        homeApi: api,
        moreApi: _MoreApi(services, account),
        favoriteApi: favorites,
      ),
    );
    api.requests[0].complete(_home('Server title'));
    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: HomeView())),
    );
    await tester.pump();
    return more;
  }

  Map<String, Object?> children(int n) => {
    'children': [
      for (var i = 1; i <= n; i++) {'id': i, 'name': 'Child $i'},
    ],
  };

  for (final (size, textSize) in const [
    (Size(412, 915), 1.0),
    (Size(320, 640), 1.0),
    (Size(360, 740), 2.0),
    (Size(1024, 1366), 1.0),
  ]) {
    for (final n in [0, 1, 2, 6]) {
      for (final language in ['en', 'es']) {
        testWidgets('$n children on ${size.width.toInt()} wide, text '
            '$textSize, $language', (tester) async {
          StringsBase.code = language;
          addTearDown(() => StringsBase.code = 'en');
          await show(
            tester,
            account: children(n),
            size: size,
            textSize: textSize,
          );
          expect(find.text('Server title'), findsOneWidget);
          expect(find.text('Be here now'), findsOneWidget);
          expect(
            find.image(const AssetImage('assets/home_arch.webp')),
            findsOneWidget,
          );
          for (var i = 1; i <= n; i++) {
            expect(find.text('Child $i'), findsOneWidget);
          }
          final add = find.text(language == 'en' ? 'Add Child' : 'Añadir hijo');
          await tester.ensureVisible(add);
          await tester.pump();
          // Swiped into view, however many there are.
          expect(tester.getCenter(add).dx, inInclusiveRange(0, size.width));
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('nothing about children or plans before the account is known', (
    tester,
  ) async {
    final more = await show(tester);
    more.user.value = null;
    await tester.pump();
    expect(find.text('My Children'), findsOneWidget);
    expect(find.text('Add Child'), findsNothing);
    expect(find.text('Upgrade Plan'), findsNothing);
  });

  testWidgets('the plan card always offers a bigger plan', (tester) async {
    final more = await show(tester);
    for (final (plan, photos, offered) in const [
      ('Free', 1, 'Premium'),
      ('Standard', 3, 'Premium'),
      ('Premium', 5, 'Pro'),
      ('Monthly', 5, 'Pro'),
      ('Pro', 10, null),
    ]) {
      more.user.value = UserModel.fromJson({
        'plan': {'id': plan, 'name': plan, 'max_photos': photos},
      });
      await tester.pump();
      expect(
        find.textContaining('Unlock more with'),
        offered == null ? findsNothing : findsOneWidget,
        reason: plan,
      );
      if (offered != null) {
        expect(find.text('Unlock more with $offered'), findsOneWidget);
      }
    }
  });

  testWidgets('pulling Home down also refreshes the children', (tester) async {
    final more = await show(tester, account: children(2));
    more.user.value = UserModel.fromJson(children(1));
    await tester.pump();
    expect(find.text('Child 2'), findsNothing);
    final refresh = controller.refreshHome();
    api.requests.last.complete(_home('Server title'));
    await refresh;
    await tester.pump();
    expect(find.text('Child 2'), findsOneWidget);
  });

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
