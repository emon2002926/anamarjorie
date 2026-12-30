import 'dart:async';
import 'dart:convert';
import 'dart:io' show Directory;

import 'package:anamarjorie/core/bindings/app_bindings.dart';
import 'package:anamarjorie/core/constants/strings/strings_base.dart';
import 'package:anamarjorie/core/services/api/services/api_cache.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/themes/themes.dart';
import 'package:anamarjorie/core/util/app_date.dart';
import 'package:anamarjorie/features/auth/models/user_model.dart';
import 'package:anamarjorie/features/children/controllers/child_controller.dart';
import 'package:anamarjorie/features/children/views/child_info_view.dart';
import 'package:anamarjorie/features/children/views/children_view.dart';
import 'package:anamarjorie/features/children/widgets/child_avatar.dart';
import 'package:anamarjorie/features/memories/data/note_drafts.dart';
import 'package:anamarjorie/features/memories/models/diary_page.dart';
import 'package:anamarjorie/features/memories/views/memories_view.dart';
import 'package:anamarjorie/features/memories/widgets/photo_viewer.dart';
import 'package:anamarjorie/features/more/controllers/more_controller.dart';
import 'package:anamarjorie/features/more/views/subscription_pricing_view.dart';
import 'package:anamarjorie/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:visibility_detector/visibility_detector.dart';

class _Picker extends Fake implements ImagePicker {
  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async => XFile('assets/home_leaves.webp');
}

/// Answers like accounts/api.py in the backend.
class _Server {
  final children = <Map<String, dynamic>>[
    {'id': 1, 'name': 'Sophia', 'birthday': '2020-05-17', 'photo_url': ''},
    {'id': 2, 'name': 'Amelia', 'birthday': null, 'photo_url': ''},
  ];
  final calls = <String>[];

  /// How many memories each child has.
  int memories = 0;
  bool photosFail = false;

  /// How many children the plan includes; null: any number.
  int? room;

  /// Holds every answer to a change until it is completed.
  Completer<void>? wait;

  late final client = MockClient.streaming((request, body) async {
    final path = request.url.path;
    final sent = await body.toBytes();
    if (request.method != 'GET') {
      calls.add(
        '${request.method} $path'
        '${request.url.hasQuery ? '?${request.url.query}' : ''}',
      );
      await wait?.future;
    }
    Object? data;
    var status = 200;
    final id = int.tryParse(path.split('/').elementAtOrNull(3) ?? '');
    final child = children.firstWhereOrNull((c) => c['id'] == id);
    switch (request.method) {
      case 'GET' when path == '/me':
        data = {
          'id': 1,
          'full_name': 'Ana',
          'plan': {
            'id': 'Silver',
            'name': 'Silver',
            'price': 3.99,
            'max_photos': 5,
            'max_children': room,
          },
          'children': children,
        };
      case 'GET' when child != null:
        data = {...child, 'memories': memories};
      case 'GET' when path == '/entries' || path == '/favorites':
        data = <Object>[];
      case 'POST' when path == '/me/children':
        children.add({'id': 9, 'photo_url': '', ..._json(sent)});
        data = children.last;
      case 'POST' when path.endsWith('/photo'):
        if (photosFail) {
          status = 400;
        } else {
          child!['photo_url'] = 'http://test.local/new.jpg';
          data = child;
        }
      case 'PATCH':
        data = child!..addAll(_json(sent));
      case 'DELETE':
        children.remove(child);
      default:
        status = 404;
    }
    final answer = jsonEncode({
      'success': status == 200,
      'message': 'Answer $status',
      'data': data,
    });
    return http.StreamedResponse(
      Stream.value(utf8.encode(answer)),
      status,
      headers: {'content-type': 'application/json'},
    );
  });

  Map<String, dynamic> _json(List<int> bytes) =>
      jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('children_test');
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
  late ChildController controller;

  Future<void> start(
    WidgetTester tester, {
    Size? size,
    String language = 'en',
  }) async {
    tester.view.physicalSize = size ?? const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // A photo that is still loading would shimmer forever here.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    addTearDown(Get.reset);
    server = _Server();
    Get.put(
      ApiServices(baseUrl: 'http://test.local', httpClient: server.client),
    );
    // First: the app keeps what is registered already.
    controller = Get.put(ChildController(picker: _Picker()));
    AppBindings.init();
    StringsBase.code = language;
    addTearDown(() => StringsBase.code = 'en');
    await tester.pumpWidget(
      GetMaterialApp(
        theme: appTheme,
        supportedLocales: const [Locale('en'), Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const ChildrenView(),
        getPages: AppPages.pages,
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Messages go away by themselves.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  /// The photo is read from the real disk; everything else runs in test time.
  Future<void> saveWithPhoto(WidgetTester tester) async {
    var done = false;
    unawaited(controller.save().whenComplete(() => done = true));
    for (var i = 0; i < 200 && !done; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    expect(done, isTrue);
  }

  testWidgets('a tap on a child’s photo shows it over the screen', (
    tester,
  ) async {
    await start(tester);
    server.children[0]
      ..['photo_url'] = 'http://test.local/full.jpg'
      ..['photo_thumbnail_url'] = 'http://test.local/small.jpg';
    await Get.find<MoreController>().loadProfile();
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ChildAvatar).first);
    // The spinner of a loading photo never comes to rest.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final viewer = tester.widget<PhotoViewer>(find.byType(PhotoViewer));
    expect(viewer.urls, ['http://test.local/full.jpg']);
    expect(find.byType(ChildInfoView), findsNothing);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewer), findsNothing);

    // The name still opens the page, and so does a circle without a photo.
    await tester.tap(find.byType(ChildAvatar).last);
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewer), findsNothing);
    expect(find.byType(ChildInfoView), findsOneWidget);
    await settle(tester);
  });

  test('the age is told as parents say it', () {
    String age(String birthday, [String day = '2026-12-26']) =>
        ChildModel.ageOn(AppDate.parse(day)!, AppDate.parse(birthday)!);
    expect(age('2026-12-26'), 'under 1 month');
    expect(age('2026-12-27'), 'under 1 month'); // Another time zone.
    expect(age('2026-11-27'), 'under 1 month');
    expect(age('2026-11-26'), '1 month');
    expect(age('2025-12-26'), '12 months');
    expect(age('2024-12-27'), '23 months');
    expect(age('2024-12-26'), '2 years');
    expect(age('2020-12-27'), '5 years');
    expect(age('2020-12-26'), '6 years');
    expect(age('2020-02-29', '2025-02-28'), '4 years');
    expect(age('2020-02-29', '2025-03-01'), '5 years');
  });

  test('an older server sends only names', () {
    final child = ChildModel.fromJson(const {'id': 1, 'name': 'Mia'});
    expect((child.birthday, child.age, child.photoUrl), (null, null, ''));
  });

  testWidgets('a plan without room says so instead of taking a name', (
    tester,
  ) async {
    await start(tester);
    final account = Get.find<MoreController>();
    Future<void> add(int? room) async {
      server.room = room;
      await account.loadProfile();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add child'));
      await tester.pumpAndSettle();
    }

    await add(2);
    expect(find.text('Your Silver plan includes 2 children.'), findsOneWidget);
    expect(find.byType(ChildInfoView), findsNothing);
    // The way to the smallest plan with room for a third child.
    await tester.tap(find.text('See plans'));
    await tester.pumpAndSettle();
    expect(find.byType(SubscriptionPricingView), findsOneWidget);
    expect(account.selectedPlan.id, 'Silver');
    Get.back();
    await settle(tester);

    // Two children from a bigger plan: both stay and can be changed.
    await add(1);
    expect(find.text('Your Silver plan includes 1 child.'), findsOneWidget);
    await settle(tester);
    await tester.tap(find.text('Sophia'));
    await tester.pumpAndSettle();
    expect(find.byType(ChildInfoView), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();

    for (final room in [3, null]) {
      await add(room);
      expect(find.byType(ChildInfoView), findsOneWidget, reason: '$room');
      Get.back();
      await tester.pumpAndSettle();
    }
    expect(server.calls, isEmpty);
  });

  testWidgets('the list shows names and ages', (tester) async {
    await start(tester);
    final age = ChildModel.ageOn(AppDate.today(), DateTime(2020, 5, 17));
    expect(find.text('Sophia'), findsOneWidget);
    expect(find.text(age), findsOneWidget);
    expect(find.text('Add a birthday'), findsOneWidget);
    // The first letter stands in for a photo.
    expect(find.text('S'), findsOneWidget);
  });

  testWidgets('a child is added with a birthday and a photo', (tester) async {
    await start(tester);
    await tester.tap(find.text('Add child'));
    await tester.pumpAndSettle();
    expect(find.text('Remove child'), findsNothing);

    // Nothing is sent without a name.
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Please enter your child’s name.'), findsOneWidget);
    expect(server.calls, isEmpty);
    await settle(tester);

    await tester.enterText(find.byType(TextField), ' Leo ');
    await tester.tap(find.text('Choose a date'));
    await tester.pumpAndSettle();
    final year = AppDate.today().year;
    await tester.tap(find.text('${year - 1}'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').first);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(controller.birthday.value?.year, year - 1);
    expect(find.textContaining('Age: '), findsOneWidget);
    await tester.tap(find.text('Add photo'));
    await tester.pumpAndSettle();
    expect(find.text('Change photo'), findsOneWidget);

    await saveWithPhoto(tester);
    await tester.pumpAndSettle();
    expect(find.byType(ChildInfoView), findsNothing);
    // Straight to the diary of the new child.
    expect(find.byType(MemoriesView), findsOneWidget);
    expect(find.text('Leo'), findsOneWidget);
    expect(server.calls, ['POST /me/children', 'POST /me/children/9/photo']);
    expect(server.children.last['name'], 'Leo');
    expect(
      server.children.last['birthday'],
      AppDate.iso(controller.birthday.value!),
    );
    final saved = Get.find<MoreController>().user.value!.children.last;
    expect(saved.photoUrl, 'http://test.local/new.jpg');
    await settle(tester);
  });

  testWidgets('a photo that fails does not add the child twice', (
    tester,
  ) async {
    await start(tester);
    controller.open();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Leo');
    await controller.choosePhoto();
    server.photosFail = true;
    await saveWithPhoto(tester);
    await tester.pumpAndSettle();
    expect(find.byType(ChildInfoView), findsOneWidget);
    expect(controller.isSaving.value, isFalse);
    await settle(tester);

    server.photosFail = false;
    await saveWithPhoto(tester);
    await tester.pumpAndSettle();
    expect(find.byType(ChildInfoView), findsNothing);
    expect(server.children.where((c) => c['name'] == 'Leo'), hasLength(1));
    expect(server.calls, [
      'POST /me/children',
      'POST /me/children/9/photo',
      'PATCH /me/children/9',
      'POST /me/children/9/photo',
    ]);
    await settle(tester);
  });

  testWidgets('name and birthday can be changed and removed', (tester) async {
    await start(tester);
    await tester.tap(find.text('Sophia'));
    await tester.pumpAndSettle();
    expect(find.text('17 May, 2020'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Sofía');
    await tester.tap(find.byTooltip('Remove birthday'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Sofía'), findsOneWidget);
    expect(find.text('Add a birthday'), findsNWidgets(2));
    expect(server.children.first['birthday'], isNull);
    // No photo was chosen, so none was sent.
    expect(server.calls, ['PATCH /me/children/1']);
    await settle(tester);
  });

  testWidgets('removing a child asks first', (tester) async {
    await start(tester);
    await tester.tap(find.text('Sophia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove child'));
    await tester.pumpAndSettle();
    expect(find.text('Remove Sophia?'), findsOneWidget);
    expect(find.textContaining('Their diary'), findsNothing);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.calls, isEmpty);

    // Its diary goes too, which the question says.
    server.memories = 12;
    NoteDrafts.save(DiaryPage(1, DateTime(2026, 12, 5)), 'Sophia', base: '');
    NoteDrafts.save(DiaryPage(2, DateTime(2026, 12, 5)), 'Amelia', base: '');
    addTearDown(NoteDrafts.clear);
    await tester.tap(find.text('Remove child'));
    await tester.pumpAndSettle();
    expect(find.textContaining('12 memories'), findsOneWidget);
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.byType(ChildInfoView), findsNothing);
    expect(find.text('Sophia'), findsNothing);
    expect(find.text('Amelia'), findsOneWidget);
    expect(server.children, hasLength(1));
    expect(server.calls, ['DELETE /me/children/1?memories=delete']);
    expect(NoteDrafts.all().single.note, 'Amelia');
    await settle(tester);
  });

  testWidgets('a late answer never closes the page of another child', (
    tester,
  ) async {
    await start(tester);
    server.wait = Completer<void>();
    await tester.tap(find.text('Sophia'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Sofía');
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Amelia'));
    await tester.pump(const Duration(seconds: 1));
    expect(controller.isSaving.value, isFalse);
    server.wait!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ChildInfoView), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Amelia'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();
    expect(find.text('Sofía'), findsOneWidget);
    await settle(tester);
  });

  testWidgets('the copy for use without a connection knows the change', (
    tester,
  ) async {
    await start(tester);
    controller.open(Get.find<MoreController>().user.value!.children.last);
    await tester.pumpAndSettle();
    controller.birthday.value = DateTime(2024, 2, 3);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final keys = [
      for (final key in GetStorage('api_cache').getKeys<Iterable<String>>())
        if (key.contains('/me')) key,
    ];
    final copy = ApiCache.read(keys.single)! as Map;
    expect(
      (copy['children'] as List).last,
      containsPair('birthday', '2024-02-03'),
    );
    await settle(tester);
  });

  for (final size in const [Size(320, 568), Size(1024, 1366)]) {
    testWidgets('both pages fit ${size.width.toInt()} in Spanish', (
      tester,
    ) async {
      await start(tester, size: size, language: 'es');
      expect(find.text('Hijos'), findsOneWidget);
      await tester.tap(find.text('Sophia'));
      await tester.pumpAndSettle();
      expect(find.text('17 de mayo de 2020'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
