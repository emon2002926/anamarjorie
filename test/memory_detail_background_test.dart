import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/widgets/image/app_network_image.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/views/memory_detail_view.dart';
import 'package:anamarjorie/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:visibility_detector/visibility_detector.dart';

class _Controller extends MemoriesController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

void main() {
  testWidgets('adding photos never changes the page background', (
    tester,
  ) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    Get.put(ApiServices(baseUrl: 'http://test.local'));
    final controller = Get.put<MemoriesController>(_Controller());
    String background() =>
        tester.widget<AppNetworkImage>(find.byType(AppNetworkImage).first).url!;

    await tester.pumpWidget(const GetMaterialApp(home: MemoryDetailView()));
    controller.backgroundUrl.value = 'http://test.local/admin.png';
    await tester.pump();
    expect(background(), 'http://test.local/admin.png');

    controller.media.assignAll(const [
      MediaModel(id: 2, kind: 'photo', url: 'http://test.local/p.png'),
    ]);
    await tester.pump();
    expect(background(), 'http://test.local/admin.png');
    expect(find.text('Photos'), findsOneWidget);
    expect(tester.takeException(), isNull);

    controller.media.clear();
    await tester.pump();
    expect(background(), 'http://test.local/admin.png');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Photos card can be dragged and stays on the page', (
    tester,
  ) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    Get.put(ApiServices(baseUrl: 'http://test.local'));
    final controller = Get.put<MemoriesController>(_Controller());
    controller.media.assignAll(const [
      MediaModel(id: 2, kind: 'photo', url: ''),
    ]);
    await tester.pumpWidget(
      GetMaterialApp(
        home: const MemoryDetailView(),
        getPages: [
          GetPage(name: AppRoutes.memoryDetail, page: () => const Scaffold()),
        ],
      ),
    );

    final title = find.text('Photos');
    final start = tester.getTopLeft(title);
    // Straight down: must move the card, not scroll the page.
    final drag = await tester.startGesture(tester.getCenter(title));
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(const Offset(0, 20));
      await tester.pump();
    }
    await drag.up();
    await tester.pump();
    final moved = tester.getTopLeft(title) - start;
    expect(moved.dx, closeTo(0, 1));
    expect(moved.dy, closeTo(200, 25));

    // The button inside the moved card still receives touches.
    expect(find.text('Add photo').hitTestable(), findsOneWidget);

    // It can be picked up again, and never leaves the page.
    await tester.drag(title, const Offset(900, 2000));
    await tester.pump();
    final card = tester.getRect(find.text('Add photo'));
    expect(card.right, lessThanOrEqualTo(412));
    expect(card.bottom, lessThanOrEqualTo(915));
    expect(tester.takeException(), isNull);

    // Reopening the day puts the card back where it was left.
    final day = controller.editingDate.value;
    final left = controller.cardPositions['photo'];
    expect(left, isNotNull);
    controller.openMemoryDetail(date: day.add(const Duration(days: 1)));
    expect(controller.cardPositions, isEmpty);
    controller.openMemoryDetail(date: day);
    expect(controller.cardPositions['photo'], left);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final (kind, title) in const [('audio', 'Audio'), ('video', 'Video')]) {
    testWidgets('$title card can be dragged and stays on the page', (
      tester,
    ) async {
      VisibilityDetectorController.instance.updateInterval = Duration.zero;
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(Get.reset);
      Get.put(ApiServices(baseUrl: 'http://test.local'));
      final controller = Get.put<MemoriesController>(_Controller());
      controller.media.assignAll([
        for (final (id, k) in const [
          (1, 'audio'),
          (2, 'audio'),
          (3, 'photo'),
          (4, 'video'),
          (5, 'video'),
        ])
          MediaModel(id: id, kind: k, url: ''),
      ]);
      await tester.pumpWidget(
        GetMaterialApp(
          home: const MemoryDetailView(),
          getPages: [
            GetPage(name: AppRoutes.memoryDetail, page: () => const Scaffold()),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      final item = find.byKey(ValueKey('${kind}_${kind == 'audio' ? 1 : 4}'));
      final state = tester.element(item);
      expect(tester.getSize(item).width, lessThan(412 * 0.6));
      // Two videos share a row.
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('video_4'))).dy,
        tester.getTopLeft(find.byKey(const ValueKey('video_5'))).dy,
      );

      // Straight up by the item itself: moves the card, not the page.
      final start = tester.getTopLeft(item);
      final drag = await tester.startGesture(tester.getCenter(item));
      for (var i = 0; i < 8; i++) {
        await drag.moveBy(const Offset(5, -20));
        await tester.pump();
      }
      await drag.up();
      await tester.pump();
      final moved = tester.getTopLeft(item) - start;
      expect(moved.dx, closeTo(40, 10));
      expect(moved.dy, closeTo(-160, 25));
      expect(controller.cardPositions.keys, [kind]);
      // The same player lives on, so a recording keeps playing.
      expect(tester.element(item), same(state));

      await tester.drag(item, const Offset(900, 2000));
      await tester.pump();
      expect(tester.getRect(item).right, lessThanOrEqualTo(412));

      // The card moved last is on top.
      await tester.drag(find.text('Photos'), const Offset(30, -60));
      await tester.pump();
      expect(controller.cardPositions.keys, [kind, 'photo']);
      await tester.drag(item, const Offset(-20, -40));
      await tester.pump();
      expect(controller.cardPositions.keys, ['photo', kind]);
      expect(tester.takeException(), isNull);

      final day = controller.editingDate.value;
      final left = controller.cardPositions[kind];
      controller.openMemoryDetail(date: day.add(const Duration(days: 1)));
      expect(controller.cardPositions, isEmpty);
      controller.openMemoryDetail(date: day);
      expect(controller.cardPositions[kind], left);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('a moved card never covers the writing', (tester) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    Get.put(ApiServices(baseUrl: 'http://test.local'));
    final controller = Get.put<MemoriesController>(_Controller());
    controller.media.assignAll(const [
      MediaModel(id: 2, kind: 'photo', url: ''),
    ]);
    await tester.pumpWidget(const GetMaterialApp(home: MemoryDetailView()));
    final title = find.text('Photos');
    final field = find.byType(TextField);

    // Dragged to the first line of the empty page.
    await tester.drag(title, const Offset(0, -600));
    await tester.pump();
    expect(tester.getTopLeft(title).dy, lessThan(tester.getCenter(field).dy));

    // The writing reaches it: it makes room, far below the last line.
    for (final lines in [3, 12, 40]) {
      controller.noteController.text = List.filled(lines, 'a').join('\n');
      await tester.pump();
      final painter = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<DiaryLinesPainter>()
          .single;
      final written = tester.getTopLeft(field).dy + lines * painter.pitch;
      expect(tester.getTopLeft(title).dy, greaterThan(written - 1));
    }

    // It cannot be dropped on the writing either.
    controller.noteController.text = List.filled(5, 'a').join('\n');
    await tester.pump();
    await tester.drag(title, const Offset(0, -900));
    await tester.pump();
    final painter = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((paint) => paint.painter)
        .whereType<DiaryLinesPainter>()
        .single;
    expect(
      tester.getTopLeft(title).dy,
      greaterThan(tester.getTopLeft(field).dy + 5 * painter.pitch - 1),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    // The pause after typing.
    await tester.pump(MemoriesController.autosaveDelay);
  });

  testWidgets('Photos card fits the diary page with any number of photos', (
    tester,
  ) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    Get.put(ApiServices(baseUrl: 'http://test.local'));
    final controller = Get.put<MemoriesController>(_Controller());
    await tester.pumpWidget(const GetMaterialApp(home: MemoryDetailView()));
    for (var count = 1; count <= 4; count++) {
      controller.media.assignAll([
        for (var i = 0; i < count; i++)
          MediaModel(id: i, kind: 'photo', url: ''),
      ]);
      await tester.pump();
      expect(tester.takeException(), isNull, reason: '$count photos');
      expect(find.text('View all'), count > 2 ? findsOneWidget : findsNothing);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('keyboard closes with Done, a tap outside or a swipe down', (
    tester,
  ) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    Get.put(ApiServices(baseUrl: 'http://test.local'));
    final controller = Get.put<MemoriesController>(_Controller());
    await tester.pumpWidget(const GetMaterialApp(home: MemoryDetailView()));
    final focus = controller.noteFocusNode;
    expect(find.text('Done'), findsNothing);

    // With and without photos.
    for (final media in [
      <MediaModel>[],
      const [MediaModel(id: 1, kind: 'photo', url: 'http://test.local/p.png')],
    ]) {
      controller.media.assignAll(media);
      Future<void> openKeyboard() async {
        // Not a double tap together with the last one.
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.byType(TextField));
        tester.view.viewInsets = const FakeViewPadding(bottom: 320);
        await tester.pump();
        await tester.enterText(find.byType(TextField), 'my note');
        await tester.pump();
        expect(focus.hasFocus, isTrue);
        expect(tester.takeException(), isNull);
      }

      await openKeyboard();
      expect(tester.getRect(find.text('Done')).bottom, lessThan(915 - 320));
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(focus.hasFocus, isFalse);
      expect(controller.noteController.text, 'my note');
      tester.view.resetViewInsets();
      await tester.pump();
      expect(find.text('Done'), findsNothing);

      await openKeyboard();
      await tester.tapAt(const Offset(8, 400));
      await tester.pump();
      expect(focus.hasFocus, isFalse);

      await openKeyboard();
      await tester.drag(find.byType(TextField), const Offset(0, 120));
      await tester.pump(const Duration(seconds: 1));
      expect(focus.hasFocus, isFalse);
      expect(controller.noteController.text, 'my note');
      tester.view.resetViewInsets();
      await tester.pump();
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
