import 'dart:async';

import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/data/memories_api.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/models/diary_page.dart';
import 'package:anamarjorie/features/memories/views/memory_detail_view.dart';
import 'package:anamarjorie/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:visibility_detector/visibility_detector.dart';

class _Controller extends MemoriesController {
  _Controller({super.api});

  @override
  // ignore: must_call_super
  void onInit() {}
}

class _Api extends MemoriesApi {
  _Api(super.api);
  final days = <Completer<DayModel>>[];
  final saved = <String>[];

  @override
  Future<DayModel> fetchDay(DiaryPage page, {bool silent = false}) {
    days.add(Completer<DayModel>());
    return days.last.future;
  }

  @override
  Future<EntryModel> saveNote(DiaryPage page, String note) async {
    saved.add(note);
    return EntryModel(id: 1, date: page.day, note: note);
  }
}

void main() {
  final day = DateTime(2026, 12, 17);
  late _Api api;
  late MemoriesController controller;

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(412, 915),
  }) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    api = _Api(Get.put(ApiServices(baseUrl: 'http://test.local')));
    controller = Get.put<MemoriesController>(_Controller(api: api));
    await tester.pumpWidget(
      GetMaterialApp(
        home: const Scaffold(),
        getPages: [
          GetPage(
            name: AppRoutes.memoryDetail,
            page: () => const MemoryDetailView(),
          ),
        ],
      ),
    );
    controller.openMemoryDetail(date: day, childId: 1);
    await tester.pumpAndSettle();
  }

  bool locked(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).readOnly;

  DayModel saved(String note) => DayModel(
    date: day,
    entry: EntryModel(id: 1, date: day, note: note),
  );

  Future<void> close(WidgetTester tester) async {
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('a slow load keeps the note locked, then shows the saved one', (
    tester,
  ) async {
    await open(tester);
    expect(locked(tester), isTrue);
    expect(find.text('Loading...'), findsOneWidget);
    // Even a note that got in some other way is not saved yet.
    controller.noteController.text = 'too early';
    await controller.saveNow();
    await tester.pump(MemoriesController.autosaveDelay * 2);
    expect(api.saved, isEmpty);

    // Tapping the page early opens the keyboard as soon as it is ready.
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
    api.days.single.complete(saved('Old note'));
    await tester.pumpAndSettle();
    expect(locked(tester), isFalse);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(controller.noteController.text, 'Old note');

    // Nothing to press: it saves itself after a pause in the typing.
    await tester.enterText(find.byType(TextField), 'Old note and');
    await tester.pump(MemoriesController.autosaveDelay ~/ 2);
    await tester.enterText(find.byType(TextField), 'Old note and more');
    await tester.pump(MemoriesController.autosaveDelay ~/ 2);
    expect(api.saved, isEmpty);
    expect(find.text('Saving…'), findsOneWidget);
    await tester.pump(MemoriesController.autosaveDelay);
    await tester.pump();
    expect(api.saved, ['Old note and more']);
    expect(find.text('Saved'), findsOneWidget);
    await close(tester);
  });

  for (final size in const [Size(412, 915), Size(320, 640)]) {
    testWidgets('a failed load can be retried (${size.width.toInt()} wide)', (
      tester,
    ) async {
      await open(tester, size: size);
      api.days[0].completeError(Exception('offline'));
      await tester.pumpAndSettle();
      expect(locked(tester), isTrue);
      expect(
        find.text('Couldn’t load this day. Try again to write.'),
        findsOneWidget,
      );
      await controller.saveNow();
      expect(api.saved, isEmpty);

      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(api.days, hasLength(2));
      api.days[1].complete(saved('Old note'));
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsNothing);
      expect(locked(tester), isFalse);
      expect(controller.noteController.text, 'Old note');
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }

  testWidgets('a day without a memory opens empty and can be written', (
    tester,
  ) async {
    await open(tester);
    api.days.single.complete(DayModel(date: day));
    await tester.pumpAndSettle();
    expect(find.text('Write here. It saves by itself.'), findsOneWidget);
    expect(find.text('Saved'), findsNothing);
    await tester.enterText(find.byType(TextField), 'First note');
    await tester.pump(MemoriesController.autosaveDelay);
    await tester.pump();
    expect(api.saved, ['First note']);
    expect(find.text('Saved'), findsOneWidget);
    await close(tester);
  });
}
