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
  testWidgets('detail background follows the first photo of the day', (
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
    expect(background(), '');
    expect(find.text('NOTE'), findsNothing);

    controller.noteFocusNode.requestFocus();
    await tester.pump();
    controller.media.assignAll(const [
      MediaModel(id: 1, kind: 'audio', url: 'http://test.local/a.m4a'),
      MediaModel(id: 2, kind: 'photo', url: 'http://test.local/p.png'),
    ]);
    controller.media.removeAt(0);
    await tester.pump();
    expect(background(), 'http://test.local/p.png');
    expect(find.text('NOTE'), findsOneWidget);
    expect(controller.noteFocusNode.hasFocus, isTrue);
    expect(tester.takeException(), isNull);

    controller.media.clear();
    await tester.pump();
    expect(background(), '');
    expect(find.text('NOTE'), findsNothing);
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
    expect(find.text('Add Image').hitTestable(), findsOneWidget);

    // It can be picked up again, and never leaves the page.
    await tester.drag(title, const Offset(900, 2000));
    await tester.pump();
    final card = tester.getRect(find.text('Add Image'));
    expect(card.right, lessThanOrEqualTo(412));
    expect(card.bottom, lessThanOrEqualTo(915));
    expect(tester.takeException(), isNull);

    // Reopening the day puts the card back where it was left.
    final day = controller.editingDate.value;
    final left = controller.photoCardPosition.value;
    controller.openMemoryDetail(date: day.add(const Duration(days: 1)));
    expect(controller.photoCardPosition.value, isNull);
    controller.openMemoryDetail(date: day);
    expect(controller.photoCardPosition.value, left);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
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

    // With and without a photo background.
    for (final media in [
      <MediaModel>[],
      const [MediaModel(id: 1, kind: 'photo', url: 'http://test.local/p.png')],
    ]) {
      controller.media.assignAll(media);
      Future<void> openKeyboard() async {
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
