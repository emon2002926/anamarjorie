import 'package:anamarjorie/core/constants/strings/strings_base.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/views/memory_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:visibility_detector/visibility_detector.dart';

class _Controller extends MemoriesController {
  final taps = <String>[];

  @override
  // ignore: must_call_super
  void onInit() {}
  @override
  Future<void> pickPhoto() async => taps.add('photo');
  @override
  Future<void> pickVideo() async => taps.add('video');
  @override
  Future<void> pickAudio() async => taps.add('audio');
  @override
  void focusNoteEditor() => taps.add('note');
}

void main() {
  for (final (size, language, labels) in const [
    (Size(412, 915), 'en', ['Photo', 'Video', 'Audio', 'Write']),
    (Size(320, 640), 'es', ['Foto', 'Video', 'Audio', 'Escribir']),
  ]) {
    testWidgets('the four buttons show on any background ($language)', (
      tester,
    ) async {
      VisibilityDetectorController.instance.updateInterval = Duration.zero;
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      StringsBase.code = language;
      addTearDown(() => StringsBase.code = 'en');
      addTearDown(tester.view.reset);
      addTearDown(Get.reset);
      Get.put(ApiServices(baseUrl: 'http://test.local'));
      final controller = _Controller();
      Get.put<MemoriesController>(controller);
      controller.backgroundUrl.value = 'http://test.local/new-page.png';
      await tester.pumpWidget(const GetMaterialApp(home: MemoryDetailView()));
      for (final label in labels) {
        await tester.tap(find.text(label));
      }
      expect(controller.taps, ['photo', 'video', 'audio', 'note']);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  for (final scale in const [1.0, 1.3]) {
    testWidgets('lines stay under the rows of the note (text x$scale)', (
      tester,
    ) async {
      VisibilityDetectorController.instance.updateInterval = Duration.zero;
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.reset);
      addTearDown(Get.reset);
      Get.put(ApiServices(baseUrl: 'http://test.local'));
      final controller = Get.put<MemoriesController>(_Controller());
      const rows = 40;
      controller.noteController.text = List.filled(rows, 'a').join('\n');
      await tester.pumpWidget(const GetMaterialApp(home: MemoryDetailView()));
      final painter = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<DiaryLinesPainter>()
          .single;
      expect(
        tester.getSize(find.byType(TextField)).height,
        closeTo(painter.pitch * rows, 1),
      );

      // They cover the whole screen and scroll together with the writing.
      final lines = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is DiaryLinesPainter,
      );
      expect(tester.getSize(lines), const Size(412, 915));
      double noteTop() => tester.getTopLeft(find.byType(TextField)).dy;
      expect(painter.firstRowTop(), closeTo(noteTop(), 0.01));
      final before = noteTop();
      await tester.dragFrom(const Offset(200, 400), const Offset(0, -150));
      await tester.pumpAndSettle();
      expect(noteTop(), lessThan(before - 50));
      expect(painter.firstRowTop(), closeTo(noteTop(), 0.01));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      // The pause after typing.
      await tester.pump(MemoriesController.autosaveDelay);
    });
  }
}
