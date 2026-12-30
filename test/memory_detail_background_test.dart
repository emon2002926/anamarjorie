import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/widgets/image/app_network_image.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/views/memory_detail_view.dart';
import 'package:anamarjorie/features/memories/widgets/media_place.dart';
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
    controller.backgroundPreviewUrl.value = 'http://test.local/small.png';
    controller.backgroundUrl.value = 'http://test.local/admin.png';
    await tester.pump();
    expect(background(), 'http://test.local/admin.png');
    // On the whole screen, and the whole picture: nothing is cut off.
    final picture = find.byType(AppNetworkImage).first;
    expect(tester.widget<AppNetworkImage>(picture).fit, BoxFit.fill);
    expect(
      tester.widget<AppNetworkImage>(picture).previewUrl,
      'http://test.local/small.png',
    );
    expect(tester.getSize(picture), const Size(412, 915));

    controller.media.assignAll(const [
      MediaModel(id: 2, kind: 'photo', url: 'http://test.local/p.png'),
    ]);
    await tester.pump();
    expect(background(), 'http://test.local/admin.png');
    expect(find.byType(MediaPicture), findsOneWidget);
    expect(tester.takeException(), isNull);

    controller.media.clear();
    await tester.pump();
    expect(background(), 'http://test.local/admin.png');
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
