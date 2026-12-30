import 'dart:async';
import 'dart:io';

import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/data/memories_api.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/models/diary_page.dart';
import 'package:anamarjorie/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class _Picker extends Fake implements ImagePicker {
  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async => [XFile('photo.png')];
}

class _DelayedApi extends MemoriesApi {
  _DelayedApi(super.api);
  final saved = Completer<EntryModel>();
  final uploaded = Completer<EntryModel>();

  @override
  Future<DayModel> fetchDay(DiaryPage page, {bool silent = false}) async =>
      DayModel(date: page.day);

  @override
  Future<EntryModel> saveNote(DiaryPage page, String note) => saved.future;

  @override
  Future<EntryModel> addMedia(
    DiaryPage page, {
    required String kind,
    required File file,
    Duration? length,
  }) => uploaded.future;
}

void main() {
  testWidgets('leaving during a save and upload preserves the next page', (
    tester,
  ) async {
    final api = _DelayedApi(Get.put(ApiServices(baseUrl: 'http://test.local')));
    final controller = MemoriesController(api: api, picker: _Picker());
    controller.childId.value = 1;
    addTearDown(() => Get.reset());
    await tester.pumpWidget(
      GetMaterialApp(
        home: const Scaffold(),
        getPages: [
          GetPage(
            name: AppRoutes.memoryDetail,
            page: () => const Scaffold(body: Text('Editor')),
          ),
        ],
      ),
    );
    final firstDay = DateTime(2026, 11, 1);
    controller.openMemoryDetail(date: firstDay);
    await tester.pumpAndSettle();
    controller.noteController.text = 'first';
    final save = controller.saveNow();
    final upload = controller.pickPhoto();
    await tester.pump();
    expect(controller.uploading.value, 'photo');
    Get.back();
    await tester.pumpAndSettle();
    controller.openMemoryDetail(date: DateTime(2026, 11, 2));
    await tester.pumpAndSettle();
    controller.noteController.text = 'new draft';
    final result = EntryModel(
      id: 1,
      date: firstDay,
      note: 'first',
      media: const [MediaModel(id: 1, kind: 'photo', url: 'first-day-photo')],
    );
    api.uploaded.complete(result);
    api.saved.complete(result);
    await Future.wait([save, upload]);
    await tester.pumpAndSettle();
    expect(find.text('Editor'), findsOneWidget);
    expect(controller.noteController.text, 'new draft');
    expect(controller.media, isEmpty);
    // No timer may outlive the test.
    await tester.pump(MemoriesController.autosaveDelay);
  });
}
