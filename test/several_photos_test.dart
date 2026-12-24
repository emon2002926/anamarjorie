import 'dart:async';
import 'dart:io';

import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/auth/models/plan_model.dart';
import 'package:anamarjorie/features/auth/models/user_model.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/data/memories_api.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/more/controllers/more_controller.dart';
import 'package:anamarjorie/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';

class _Memories extends MemoriesController {
  _Memories({super.api, super.picker});

  @override
  // ignore: must_call_super
  void onInit() {}
}

class _More extends MoreController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

/// Hands over [chosen] files, however many were asked for (as Android does).
class _Picker extends Fake implements ImagePicker {
  int chosen = 0;
  int? limit;
  String video = '';

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    this.limit = limit;
    return [for (var i = 1; i <= chosen; i++) XFile('photo$i.jpg')];
  }

  @override
  Future<XFile?> pickVideo({
    required ImageSource source,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    Duration? maxDuration,
  }) async => XFile(video);
}

/// A server with the files of every day. An upload waits for [next].
class _Api extends MemoriesApi {
  _Api(super.api);
  final days = <int, List<MediaModel>>{};
  final sent = <String>[];
  Completer<void> _gate = Completer();
  bool fail = false;
  int _id = 0;

  EntryModel _entry(DateTime date) =>
      EntryModel(id: 1, date: date, media: [...?days[date.day]]);

  void next() {
    final gate = _gate;
    _gate = Completer();
    gate.complete();
  }

  @override
  Future<DayModel> fetchDay(DateTime date, {bool silent = false}) async =>
      DayModel(
        date: date,
        entry: days[date.day]?.isEmpty ?? true ? null : _entry(date),
      );

  @override
  Future<EntryModel> saveNote(DateTime date, String note) async => _entry(date);

  @override
  Future<EntryModel> addMedia(
    DateTime date, {
    required String kind,
    required File file,
  }) async {
    sent.add('${date.day} ${file.path}');
    await _gate.future;
    if (fail) throw Exception('offline');
    days
        .putIfAbsent(date.day, () => [])
        .add(MediaModel(id: ++_id, kind: kind, url: ''));
    return _entry(date);
  }

  @override
  Future<EntryModel> deleteMedia(int mediaId) async {
    late DateTime day;
    days.forEach((number, media) {
      if (media.any((m) => m.id == mediaId)) day = DateTime(2026, 12, number);
      media.removeWhere((m) => m.id == mediaId);
    });
    return _entry(day);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('several_photos_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    await GetStorage.init();
  });
  setUp(() => GetStorage().erase());

  final first = DateTime(2026, 12, 1);
  late _Api api;
  late _Picker picker;
  late MemoriesController controller;

  Future<void> open(WidgetTester tester, {String plan = 'Standard'}) async {
    addTearDown(Get.reset);
    api = _Api(Get.put(ApiServices(baseUrl: 'http://test.local')));
    picker = _Picker();
    controller = Get.put<MemoriesController>(
      _Memories(api: api, picker: picker),
    );
    controller.visibleMonth.value = first;
    Get.put<MoreController>(_More()).user.value = UserModel(
      id: 1,
      fullName: 'Mom',
      email: 'm@e.c',
      plan: PlanModel.tiers.firstWhere((p) => p.id == plan),
    );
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
    controller.openMemoryDetail(date: first);
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester) async {
    api.next();
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  List<int> shown() => [for (final m in controller.media) m.id];

  testWidgets('only as many as the day has room for, one after the other', (
    tester,
  ) async {
    await open(tester);
    controller.media.add(const MediaModel(id: 90, kind: 'photo', url: ''));
    api.days[1] = [...controller.media];
    picker.chosen = 5;
    unawaited(controller.pickPhoto());
    await tester.pumpAndSettle();
    expect(picker.limit, 2);
    // The other three have no place, and the app says why.
    expect(
      find.text('Your Standard plan includes 3 photos per day.'),
      findsOneWidget,
    );
    expect(api.sent, ['1 photo1.jpg']);
    expect(controller.uploading.value, 'photo');
    await next(tester);
    expect(shown(), [90, 1]);
    expect(controller.uploading.value, 'photo');
    await next(tester);
    expect(shown(), [90, 1, 2]);
    expect(api.sent, ['1 photo1.jpg', '1 photo2.jpg']);
    expect(controller.isUploading, isFalse);
    // The other tabs reload once, not for every photo.
    expect(controller.savedCount.value, 1);
    await close(tester);
  });

  testWidgets('one that fails keeps the ones before it', (tester) async {
    await open(tester);
    picker.chosen = 3;
    unawaited(controller.pickPhoto());
    await tester.pump();
    await next(tester);
    api.fail = true;
    await next(tester);
    expect(shown(), [1]);
    expect(api.sent, hasLength(2));
    expect(controller.isUploading, isFalse);
    expect(controller.savedCount.value, 1);
    // The next try has room for the rest.
    api.fail = false;
    unawaited(controller.pickPhoto());
    await tester.pump();
    expect(picker.limit, 2);
    await next(tester);
    await next(tester);
    expect(shown(), [1, 2, 3]);
    await close(tester);
  });

  testWidgets('the rest goes to its own day after the page is closed', (
    tester,
  ) async {
    await open(tester);
    picker.chosen = 3;
    unawaited(controller.pickPhoto());
    await tester.pump();
    Get.back();
    await tester.pumpAndSettle();
    controller.openMemoryDetail(date: DateTime(2026, 12, 2));
    await tester.pumpAndSettle();
    expect(controller.isUploading, isFalse);
    await next(tester);
    expect(shown(), isEmpty);
    Get.back();
    await tester.pumpAndSettle();

    // Opened again, the day shows them coming in.
    controller.openMemoryDetail(date: first);
    await tester.pumpAndSettle();
    expect(shown(), [1]);
    expect(controller.uploading.value, 'photo');
    await next(tester);
    await next(tester);
    expect(shown(), [1, 2, 3]);
    expect(controller.isUploading, isFalse);
    expect(api.sent.map((file) => file[0]), ['1', '1', '1']);
    expect(api.days.keys, [1]);
    await close(tester);
  });

  testWidgets('photos on their way do not bring a deleted memory back', (
    tester,
  ) async {
    await open(tester);
    picker.chosen = 3;
    unawaited(controller.pickPhoto());
    await tester.pump();
    await next(tester);
    expect(controller.memories, hasLength(1));
    unawaited(controller.deleteMemory());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    // The second one was still being sent.
    await next(tester);
    expect(controller.isDeleting.value, isFalse);
    expect(api.sent, hasLength(2));
    expect(api.days[1], isEmpty);
    expect(controller.memories, isEmpty);
    await close(tester);
  });

  testWidgets('a video the server would refuse is not sent', (tester) async {
    await open(tester, plan: 'Premium');
    final file = File('${Directory.systemTemp.path}/several_photos_test.mp4');
    addTearDown(file.deleteSync);
    picker.video = file.path;
    Future<void> pick(int bytes) async {
      // Real files need real time.
      await tester.runAsync(() async {
        final sized = file.openSync(mode: FileMode.write)..truncateSync(bytes);
        sized.closeSync();
        unawaited(controller.pickVideo());
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
    }

    const most = MemoriesController.maxUploadMb * 1024 * 1024;
    await pick(most + 1);
    expect(
      find.text('This video is too big. It can be up to 100 MB.'),
      findsOneWidget,
    );
    expect(api.sent, isEmpty);
    await pick(most);
    expect(api.sent, hasLength(1));
    await next(tester);
    await close(tester);
  });
}
