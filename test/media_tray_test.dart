import 'dart:convert';

import 'package:anamarjorie/core/constants/language_controller.dart';
import 'package:anamarjorie/core/constants/strings/strings_base.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/auth/models/plan_model.dart';
import 'package:anamarjorie/features/auth/models/user_model.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/services/video_still.dart';
import 'package:anamarjorie/features/memories/views/memory_detail_view.dart';
import 'package:anamarjorie/features/memories/widgets/audio_player_tile.dart';
import 'package:anamarjorie/features/memories/widgets/media_place.dart';
import 'package:anamarjorie/features/memories/widgets/media_tray.dart';
import 'package:anamarjorie/features/memories/widgets/photo_viewer.dart';
import 'package:anamarjorie/features/memories/widgets/upload_spinner.dart';
import 'package:anamarjorie/features/memories/widgets/video_player_page.dart';
import 'package:anamarjorie/features/more/controllers/more_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:visibility_detector/visibility_detector.dart';

class _Controller extends MemoriesController {
  final removed = <int>[];
  final picked = <String>[];

  @override
  // ignore: must_call_super
  void onInit() {}
  @override
  Future<void> removeMedia(MediaModel item) async => removed.add(item.id);
  @override
  Future<void> pick(String kind) async => picked.add(kind);
}

class _More extends MoreController {
  final opened = <String?>[];

  @override
  // ignore: must_call_super
  void onInit() {}
  @override
  void openSubscription({PlanModel? plan}) => opened.add(plan?.id);
}

List<MediaModel> _photos(int count) => [
  for (var id = 1; id <= count; id++)
    MediaModel(id: id, kind: 'photo', url: ''),
];

const _voice = MediaModel(
  id: 50,
  kind: 'audio',
  url: '',
  length: Duration(seconds: 36),
);
const _video = MediaModel(id: 60, kind: 'video', url: 'http://test.local/v');

void main() {
  late _Controller controller;
  final tray = find.byType(MediaTray);
  final saved = find.byType(SavedPlace);
  final toolbar = find.byIcon(Icons.photo_camera_outlined);
  final locks = find.byWidgetPredicate((w) => w is EmptyPlace && w.isLocked);
  final free = find.byWidgetPredicate((w) => w is EmptyPlace && !w.isLocked);

  Future<void> open(
    WidgetTester tester, {
    String plan = 'Silver',
    List<MediaModel> media = const [],
    Size size = const Size(412, 915),
    double textScale = 1,
  }) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    VideoStill.testLoader ??= (_) async => null;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    addTearDown(() => VideoStill.testLoader = null);
    Get.put(ApiServices(baseUrl: 'http://test.local'));
    Get.put(LanguageController());
    Get.put<MoreController>(_More()).user.value = UserModel(
      id: 1,
      fullName: 'Mom',
      email: 'm@e.c',
      plan: PlanModel.tiers.firstWhere((p) => p.id == plan),
    );
    controller = _Controller();
    Get.put<MemoriesController>(controller);
    controller.media.assignAll(media);
    await tester.pumpWidget(const GetMaterialApp(home: MemoryDetailView()));
    await tester.pump();
  }

  Future<void> close(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  /// Files, free places and locks.
  (int, int, int) places() => (
    saved.evaluate().length,
    free.evaluate().length,
    locks.evaluate().length,
  );

  Future<void> tapTab(WidgetTester tester, String name) async {
    await tester.tap(find.descendant(of: tray, matching: find.text(name)));
    await tester.pumpAndSettle();
  }

  testWidgets('closed it says how much there is; a tap opens and closes it', (
    tester,
  ) async {
    await open(tester, media: [..._photos(2), _voice]);
    expect(find.text('My Media'), findsOneWidget);
    expect(find.text('2 photos • 0 videos • 1 audio'), findsOneWidget);
    for (final count in ['2/5', '0/1', '1/5']) {
      expect(find.text(count), findsOneWidget);
    }
    expect(saved, findsNothing);
    final closed = tester.getRect(tray);
    expect(closed.bottom, lessThan(tester.getTopLeft(toolbar).dy));

    await tester.tap(find.text('My Media'));
    await tester.pumpAndSettle();
    expect(find.text('My Media Library'), findsOneWidget);
    expect(find.text('(2/5)'), findsOneWidget);
    expect(places(), (2, 3, 0));
    // It grows upwards, over the paper; the buttons stay.
    expect(tester.getRect(tray).bottom, closeTo(closed.bottom, 0.1));
    expect(tester.getRect(tray).top, lessThan(closed.top - 80));
    // The client doesn't want this one.
    expect(find.textContaining('More space'), findsNothing);

    await tester.tap(find.text('My Media Library'));
    await tester.pumpAndSettle();
    expect(tester.getRect(tray), closed);

    await tester.fling(tray, const Offset(0, -80), 900);
    await tester.pumpAndSettle();
    expect(controller.mediaOpen.value, isTrue);
    await tester.fling(find.text('My Media Library'), const Offset(0, 80), 900);
    await tester.pumpAndSettle();
    expect(controller.mediaOpen.value, isFalse);
    await close(tester);
  });

  testWidgets('the back button of the phone closes My Media first', (
    tester,
  ) async {
    await open(tester, media: _photos(1));
    await tester.tap(find.text('My Media'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(controller.mediaOpen.value, isFalse);
    expect(find.byType(MemoryDetailView), findsOneWidget);
    await close(tester);
  });

  testWidgets('Basic: locks on what the bigger plan has', (tester) async {
    await open(tester, plan: 'Basic', media: _photos(1));
    // Videos are not in the plan: a lock, not "0/0".
    expect(find.text('1/1'), findsOneWidget);
    expect(find.text('0/0'), findsNothing);
    expect(
      find.descendant(of: tray, matching: find.byIcon(Icons.lock_rounded)),
      findsOneWidget,
    );
    await tester.tap(find.text('My Media'));
    await tester.pumpAndSettle();
    expect(places(), (1, 0, 4));

    await tester.tap(locks.first);
    await tester.pumpAndSettle();
    expect(
      find.text('Your Basic plan includes 1 photo per day.'),
      findsOneWidget,
    );
    expect(find.text('See plans'), findsOneWidget);
    await tapTab(tester, 'Videos');
    expect(places(), (0, 0, 1));
    await tapTab(tester, 'Audio');
    expect(places(), (0, 1, 4));
    expect(controller.picked, isEmpty);
    await tester.tap(free);
    expect(controller.picked, ['audio']);
    await close(tester);
  });

  testWidgets('the free plan has a way to the next plan, others do not', (
    tester,
  ) async {
    final more = find.descendant(of: tray, matching: find.text('Upgrade'));
    await open(tester, plan: 'Basic');
    expect(more, findsNothing);
    await tester.tap(find.text('My Media'));
    await tester.pumpAndSettle();
    expect(find.text('5 photos a day with Silver'), findsOneWidget);
    await tapTab(tester, 'Videos');
    expect(find.text('1 video a day with Silver'), findsOneWidget);
    await tapTab(tester, 'Audio');
    expect(find.text('5 recordings a day with Silver'), findsOneWidget);
    await tester.tap(more);
    final account = Get.find<MoreController>() as _More;
    expect(account.opened, ['Silver']);

    // It goes away as soon as there is a paid plan.
    account.user.value = UserModel(
      id: 1,
      fullName: 'Mom',
      email: 'm@e.c',
      plan: PlanModel.tiers.firstWhere((p) => p.id == 'Silver'),
    );
    await tester.pumpAndSettle();
    expect(controller.mediaOpen.value, isTrue);
    expect(more, findsNothing);
    await close(tester);
  });

  testWidgets('more than fit are swiped sideways', (tester) async {
    await open(tester, plan: 'Gold', media: _photos(9));
    await tester.tap(find.text('My Media'));
    await tester.pumpAndSettle();
    expect(places(), (9, 1, 0));
    expect(tester.getRect(saved.at(4)).right, lessThan(412));
    expect(tester.getRect(free).left, greaterThan(412));
    await tester.drag(saved.at(3), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(tester.getRect(free).right, lessThan(412));
    await tester.tap(free);
    expect(controller.picked, ['photo']);
    await close(tester);
  });

  testWidgets('a file on its way has its place, also after five', (
    tester,
  ) async {
    await open(tester, plan: 'Gold', media: _photos(7));
    controller.uploading.value = 'photo';
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Adding your photo…'), findsOneWidget);
    controller.uploading.value = 'video';
    controller.isShrinking.value = true;
    await tester.pump();
    expect(find.text('Getting your video ready…'), findsOneWidget);
    controller.showMedia(kind: 'video');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Getting your video ready…'), findsOneWidget);
    controller.isShrinking.value = false;
    controller.uploading.value = null;
    controller.showMedia(kind: 'photo');
    await tester.pumpAndSettle();
    controller.uploading.value = 'photo';
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 400));
    final spinner = find.byType(UploadSpinner);
    expect(spinner, findsOneWidget);
    expect(tester.getRect(spinner).right, lessThan(412));
    // It took the free place.
    expect(free, findsNothing);
    controller.uploading.value = null;
    controller.media.add(const MediaModel(id: 8, kind: 'photo', url: ''));
    await tester.pumpAndSettle();
    expect(tester.getRect(saved.last).right, lessThan(412));
    await close(tester);
  });

  testWidgets('a tap opens a file, and it can be removed there', (
    tester,
  ) async {
    await open(tester, media: [..._photos(3), _voice, _video]);
    controller.showMedia();
    await tester.pumpAndSettle();
    await tester.tap(saved.at(1));
    await tester.pumpAndSettle();
    final viewer = tester.widget<PhotoViewer>(find.byType(PhotoViewer));
    expect((viewer.urls.length, viewer.first), (3, 1));
    // The one that is seen, not the one that was tapped.
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewer), findsNothing);
    expect(controller.removed, [3]);

    await tester.longPress(saved.first);
    expect(controller.removed, [3, 1]);

    await tapTab(tester, 'Audio');
    expect(find.text('0:36'), findsOneWidget);
    await tester.tap(saved);
    await tester.pumpAndSettle();
    expect(find.byType(AudioPlayerTile), findsOneWidget);
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.byType(AudioPlayerTile), findsNothing);

    await tapTab(tester, 'Videos');
    await tester.tap(saved);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(VideoPlayerPage), findsOneWidget);
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.byType(VideoPlayerPage), findsNothing);
    expect(controller.removed, [3, 1, 50, 60]);
    await close(tester);
  });

  testWidgets('a video shows its first picture and its length', (tester) async {
    final pixel = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
    );
    for (final readable in [true, false]) {
      VideoStill.testLoader = (_) async => readable
          ? VideoStill(picture: pixel, length: const Duration(seconds: 24))
          : null;
      await open(tester, media: [_video]);
      controller.showMedia(kind: 'video');
      await tester.pumpAndSettle();
      final picture = find.descendant(of: saved, matching: find.byType(Image));
      expect(picture, readable ? findsOneWidget : findsNothing);
      expect(find.text('0:24'), readable ? findsOneWidget : findsNothing);
      await close(tester);
      Get.reset();
    }
  });

  testWidgets('it makes room for the keyboard and is still open after', (
    tester,
  ) async {
    await open(tester, media: _photos(2));
    controller.showMedia();
    await tester.pumpAndSettle();
    final field = find.byType(TextField);
    await tester.tap(field);
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pump();
    expect(tray, findsNothing);
    await tester.enterText(field, 'my note');
    await tester.tap(find.text('Done'));
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.text('My Media Library'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a long note is never under it, open or closed', (tester) async {
    await open(tester, media: _photos(2));
    controller.noteController.text = List.filled(50, 'a').join('\n');
    final page = find.byWidgetPredicate(
      (w) => w is SingleChildScrollView && w.controller != null,
    );
    for (final isOpen in [false, true]) {
      controller.showMedia(open: isOpen);
      await tester.pumpAndSettle();
      await tester.drag(page.first, const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(TextField)).bottom,
        lessThanOrEqualTo(tester.getRect(tray).top + 1),
      );
    }
    await close(tester);
  });

  testWidgets('a tap on the empty paper goes on writing, or stops', (
    tester,
  ) async {
    await open(tester, media: _photos(3));
    controller.noteController.text = 'my note';
    await tester.pump();
    final focus = controller.noteFocusNode;
    final paper = Offset(206, tester.getRect(tray).top - 40);
    controller.noteController.selection = const TextSelection.collapsed(
      offset: 0,
    );
    await tester.tapAt(paper);
    await tester.pump(const Duration(milliseconds: 500));
    expect(focus.hasFocus, isTrue);
    expect(controller.noteController.selection.baseOffset, 7);
    await tester.tapAt(paper);
    await tester.pump(const Duration(milliseconds: 500));
    expect(focus.hasFocus, isFalse);
    // Before the day has loaded: nothing.
    controller.isLoadingDay.value = true;
    await tester.pump();
    await tester.tapAt(paper);
    await tester.pump(const Duration(milliseconds: 500));
    expect(focus.hasFocus, isFalse);
    await close(tester);
  });

  testWidgets('after a change to a smaller plan everything is still there', (
    tester,
  ) async {
    await open(tester, plan: 'Basic', media: [..._photos(4), _video]);
    // Not "4/1".
    expect(find.text('4/1'), findsNothing);
    expect(find.text('4 of 1'), findsNothing);
    await tester.tap(find.text('My Media'));
    await tester.pumpAndSettle();
    expect(places(), (4, 0, 1));
    await tapTab(tester, 'Videos');
    expect(saved, findsOneWidget);
    await close(tester);
  });

  for (final (size, scale) in const [
    (Size(320, 568), 1.0),
    (Size(320, 568), 1.8),
    (Size(412, 915), 1.5),
    (Size(820, 1180), 1.3),
  ]) {
    for (final (language, plan) in const [
      ('en', 'Gold'),
      ('es', 'Gold'),
      ('en', 'Basic'),
      ('es', 'Basic'),
    ]) {
      testWidgets(
        '$plan fits ${size.width.toInt()} wide, text x$scale, $language',
        (tester) async {
          addTearDown(() => StringsBase.code = 'en');
          await open(
            tester,
            size: size,
            textScale: scale,
            plan: plan,
            media: [..._photos(20), _voice, _video],
          );
          StringsBase.code = language;
          controller.media.refresh();
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          for (final kind in ['photo', 'video', 'audio']) {
            controller.showMedia(kind: kind);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(
              tester.getRect(tray).bottom,
              lessThan(tester.getTopLeft(toolbar).dy),
            );
            expect(tester.getRect(tray).top, greaterThan(60));
          }
          await close(tester);
        },
      );
    }
  }
}
