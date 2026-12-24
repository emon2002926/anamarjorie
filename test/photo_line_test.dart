import 'dart:convert';
import 'dart:math' as math;

import 'package:anamarjorie/core/constants/strings/strings_base.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/services/video_still.dart';
import 'package:anamarjorie/features/memories/views/memory_detail_view.dart';
import 'package:anamarjorie/features/memories/widgets/audio_player_tile.dart';
import 'package:anamarjorie/features/memories/widgets/photo_line.dart';
import 'package:anamarjorie/features/memories/widgets/upload_spinner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:visibility_detector/visibility_detector.dart';

class _Controller extends MemoriesController {
  final removed = <int>[];

  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  Future<void> removeMedia(MediaModel item) async => removed.add(item.id);
}

const _voice = MediaModel(id: 50, kind: 'audio', url: '');
const _video = MediaModel(id: 60, kind: 'video', url: 'http://test.local/v');

List<MediaModel> _photos(int count) => [
  for (var id = 1; id <= count; id++)
    MediaModel(id: id, kind: 'photo', url: ''),
];

String _lines(int count) => List.filled(count, 'a').join('\n');

void main() {
  late _Controller controller;
  final field = find.byType(TextField);
  final voice = find.byType(AudioPlayerTile);
  final line = find.byType(PhotoLine);
  final toolbar = find.byIcon(Icons.photo_camera_outlined);
  Finder print(int id) => find.byKey(ValueKey('photo_$id'));

  Future<void> open(
    WidgetTester tester, {
    List<MediaModel> media = const [],
    String note = '',
    Size size = const Size(412, 915),
    double textScale = 1,
  }) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    Get.put(ApiServices(baseUrl: 'http://test.local'));
    controller = _Controller();
    Get.put<MemoriesController>(controller);
    controller.noteController.text = note;
    controller.media.assignAll(media);
    await tester.pumpWidget(const GetMaterialApp(home: MemoryDetailView()));
    await tester.pump();
  }

  Future<void> close(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  }

  double rowHeight(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.painter)
      .whereType<DiaryLinesPainter>()
      .single
      .pitch;

  for (final scale in const [1.0, 1.3]) {
    testWidgets('typing pushes the voice down row by row (text x$scale)', (
      tester,
    ) async {
      await open(tester, media: [_voice, ..._photos(1)], textScale: scale);
      final row = rowHeight(tester);
      for (final count in [1, 4, 5, 30, 2]) {
        controller.noteController.text = _lines(count);
        await tester.pump();
        final box = tester.getRect(voice);
        expect(
          box.top,
          closeTo(tester.getTopLeft(field).dy + count * row, 1),
          reason: '$count lines',
        );
        // Whole rows: the lines stay under the writing.
        expect(box.height, closeTo(row * 2, 0.01));
        expect(tester.getTopLeft(line).dy, greaterThanOrEqualTo(box.bottom));
      }
      await close(tester);
    });
  }

  testWidgets('photos rest at the bottom, and follow a long note', (
    tester,
  ) async {
    await open(tester, media: [_voice, ..._photos(4)], note: _lines(3));
    double toolbarTop() => tester.getTopLeft(toolbar).dy;
    final resting = tester.getRect(line);
    expect(resting.bottom, inInclusiveRange(toolbarTop() - 60, toolbarTop()));
    expect(resting.top - tester.getRect(voice).bottom, greaterThan(100));

    // Another line is no reason for them to move.
    controller.noteController.text = _lines(4);
    await tester.pump();
    expect(tester.getRect(line), resting);

    controller.noteController.text = _lines(40);
    await tester.pump();
    expect(tester.getTopLeft(line).dy, greaterThan(915));
    await tester.drag(field, const Offset(0, -2000));
    await tester.pumpAndSettle();
    final box = tester.getRect(line);
    expect(box.bottom, lessThanOrEqualTo(toolbarTop()));
    expect(box.top, inInclusiveRange(0, 915));
    expect(box.top - tester.getRect(voice).bottom, inInclusiveRange(0, 60));
    await close(tester);
  });

  testWidgets('photos hide while writing and come back as they were', (
    tester,
  ) async {
    await open(tester, media: [_voice, ..._photos(5)], note: _lines(3));
    await tester.drag(line, const Offset(-150, 0));
    await tester.pumpAndSettle();
    final swiped = tester.getTopLeft(print(3));

    await tester.tap(field);
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pump();
    expect(line, findsNothing);
    expect(voice, findsOneWidget);

    // The voice stays in sight under the line being typed.
    controller.noteController.value = TextEditingValue(
      text: _lines(30),
      selection: const TextSelection.collapsed(offset: 59),
    );
    await tester.enterText(field, _lines(31));
    await tester.pumpAndSettle();
    final done = tester.getTopLeft(find.text('Done')).dy;
    expect(tester.getRect(voice).bottom, lessThanOrEqualTo(done + 1));

    controller.noteController.text = _lines(3);
    await tester.tap(find.text('Done'));
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(print(3)), swiped);
    await close(tester);
  });

  for (final size in const [Size(412, 915), Size(320, 640), Size(820, 1180)]) {
    testWidgets('photos never touch (${size.width.toInt()} wide)', (
      tester,
    ) async {
      await open(tester, size: size);
      // As painted, so leaning to one side counts too.
      (double, double) sides(int id) {
        final paper = tester.renderObject<RenderBox>(
          find.descendant(of: print(id), matching: find.byType(Stack)).first,
        );
        final corners = [
          for (final x in [0.0, paper.size.width])
            for (final y in [0.0, paper.size.height])
              paper.localToGlobal(Offset(x, y)).dx,
        ];
        return (corners.reduce(math.min), corners.reduce(math.max));
      }

      for (var count = 1; count <= 6; count++) {
        controller.media.assignAll(_photos(count));
        await tester.pump();
        for (var id = 1; id < count; id++) {
          expect(
            sides(id + 1).$1 - sides(id).$2,
            greaterThan(4),
            reason: '$count photos, between $id and ${id + 1}',
          );
        }
        // All of them can be reached.
        expect(sides(1).$1, greaterThanOrEqualTo(0));
        await tester.drag(line, const Offset(-2000, 0));
        await tester.pumpAndSettle();
        expect(sides(count).$2, lessThanOrEqualTo(size.width));
        await tester.drag(line, const Offset(2000, 0));
        await tester.pumpAndSettle();
      }
      await close(tester);
    });
  }

  testWidgets('a tap opens a photo, holding one asks to remove it', (
    tester,
  ) async {
    await open(tester, media: [_voice, ..._photos(3)], note: 'Text');
    await tester.tap(print(2));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);

    await tester.longPress(print(3));
    await tester.longPress(voice);
    expect(controller.removed, [3, 50]);
    await close(tester);
  });

  for (final kind in const ['photo', 'video', 'audio']) {
    testWidgets('the page scrolls to a $kind on its way', (tester) async {
      await open(tester, media: _photos(4), note: _lines(40));
      final spinner = find.byType(UploadSpinner);
      expect(spinner, findsNothing);
      controller.uploading.value = kind;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
      final place = tester.getCenter(spinner);
      expect(place.dx, inInclusiveRange(0, 412));
      expect(
        place.dy,
        inInclusiveRange(100, tester.getTopLeft(toolbar).dy - 10),
      );

      controller.uploading.value = null;
      controller.media.add(MediaModel(id: 5, kind: kind, url: ''));
      await tester.pump();
      expect(spinner, findsNothing);
      final item = tester.getCenter(find.byKey(ValueKey('${kind}_5')));
      expect(item.dx, inInclusiveRange(0, 412));
      expect(item.dy, closeTo(place.dy, 20));
      await close(tester);
    });
  }

  testWidgets('a video shows its first picture and its length', (tester) async {
    addTearDown(() => VideoStill.testLoader = null);
    final pixel = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
    );
    for (final readable in [true, false]) {
      final asked = <String>[];
      VideoStill.testLoader = (url) async {
        asked.add(url);
        return readable
            ? VideoStill(picture: pixel, length: const Duration(seconds: 24))
            : null;
      };
      await open(tester, media: [_video, ..._photos(2)]);
      await tester.pump();
      expect(asked, ['http://test.local/v']);
      final picture = find.descendant(of: line, matching: find.byType(Image));
      expect(picture, readable ? findsOneWidget : findsNothing);
      expect(find.text('0:24'), readable ? findsOneWidget : findsNothing);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      await close(tester);
      Get.reset();
    }
  });

  testWidgets('a tap on the empty paper goes on writing, or stops', (
    tester,
  ) async {
    await open(tester, media: [_voice, ..._photos(3)], note: 'my note');
    final focus = controller.noteFocusNode;
    final paper = Offset(206, tester.getRect(voice).bottom + 80);
    controller.noteController.selection = const TextSelection.collapsed(
      offset: 0,
    );
    await tester.tapAt(paper);
    await tester.pump();
    expect(focus.hasFocus, isTrue);
    expect(controller.noteController.selection.baseOffset, 7);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tapAt(paper);
    await tester.pump();
    expect(focus.hasFocus, isFalse);

    // Just beside a photo, or before the day has loaded: nothing.
    await tester.pump(const Duration(milliseconds: 500));
    final gap = tester.getRect(print(1)).centerRight + const Offset(7, 0);
    await tester.tapAt(gap);
    await tester.pump(const Duration(milliseconds: 500));
    expect(focus.hasFocus, isFalse);
    controller.isLoadingDay.value = true;
    await tester.pump();
    await tester.tapAt(paper);
    await tester.pump(const Duration(milliseconds: 500));
    expect(focus.hasFocus, isFalse);
    await close(tester);
  });

  testWidgets('the most a plan allows fits a small phone', (tester) async {
    await open(
      tester,
      size: const Size(320, 568),
      textScale: 1.3,
      note: _lines(3),
      media: [
        for (var id = 50; id < 53; id++)
          MediaModel(id: id, kind: 'audio', url: ''),
        for (var id = 60; id < 63; id++)
          MediaModel(id: id, kind: 'video', url: ''),
        ..._photos(10),
      ],
    );
    expect(voice, findsNWidgets(3));
    expect(tester.takeException(), isNull);
    // The page scrolls down to the photos, and those sideways to the last one.
    await tester.drag(field, const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.drag(line, const Offset(-3000, 0));
    await tester.pumpAndSettle();
    final last = tester.getRect(print(10));
    expect(last.right, lessThanOrEqualTo(320));
    expect(last.bottom, lessThanOrEqualTo(tester.getTopLeft(toolbar).dy));
    await close(tester);
  });

  testWidgets('everything fits a small phone with big text', (tester) async {
    addTearDown(() => StringsBase.code = 'en');
    StringsBase.code = 'es';
    await open(
      tester,
      size: const Size(320, 568),
      textScale: 1.8,
      note: 'Hoy fuimos al mar por primera vez y no paraba de reír.',
      media: [_voice, _video, ..._photos(5)],
    );
    expect(tester.takeException(), isNull);
    controller.uploading.value = 'audio';
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await close(tester);
  });
}
