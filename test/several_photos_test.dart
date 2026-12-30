import 'dart:async';
import 'dart:io';

import 'package:anamarjorie/core/constants/language_controller.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/auth/models/plan_model.dart';
import 'package:anamarjorie/features/auth/models/storage_space.dart';
import 'package:anamarjorie/features/auth/models/user_model.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/data/memories_api.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/models/diary_page.dart';
import 'package:anamarjorie/features/memories/services/video_length.dart';
import 'package:anamarjorie/features/memories/services/video_shrinker.dart';
import 'package:anamarjorie/features/memories/services/voice_recorder.dart';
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
  final lengths = <Duration?>[];
  Completer<void> _gate = Completer();
  bool fail = false;
  int _id = 0;

  /// What the server says after a change of files.
  StorageSpace? storage;

  EntryModel _entry(DateTime date) => EntryModel(
    id: 1,
    date: date,
    media: [...?days[date.day]],
    storage: storage,
  );

  void next() {
    final gate = _gate;
    _gate = Completer();
    gate.complete();
  }

  @override
  Future<DayModel> fetchDay(DiaryPage page, {bool silent = false}) async =>
      DayModel(
        date: page.day,
        entry: days[page.day.day]?.isEmpty ?? true ? null : _entry(page.day),
      );

  @override
  Future<EntryModel> saveNote(DiaryPage page, String note) async =>
      _entry(page.day);

  @override
  Future<EntryModel> addMedia(
    DiaryPage page, {
    required String kind,
    required File file,
    Duration? length,
  }) async {
    final date = page.day;
    sent.add('${date.day} ${file.path}');
    lengths.add(length);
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

UserModel _user(String plan, {StorageSpace? storage}) => UserModel(
  id: 1,
  storage: storage,
  fullName: 'Mom',
  email: 'm@e.c',
  plan: PlanModel.tiers.firstWhere((p) => p.id == plan),
);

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
    // The recorder of the phone.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.llfbandit.record/messages'),
          (_) async => null,
        );
  });
  setUp(() => GetStorage().erase());

  final first = DateTime(2026, 12, 1);
  late _Api api;
  late _Picker picker;
  late MemoriesController controller;

  Future<void> open(WidgetTester tester, {String plan = 'Silver'}) async {
    addTearDown(Get.reset);
    api = _Api(Get.put(ApiServices(baseUrl: 'http://test.local')));
    picker = _Picker();
    controller = Get.put<MemoriesController>(
      _Memories(api: api, picker: picker),
    );
    controller.visibleMonth.value = first;
    controller.childId.value = 1;
    Get.put(LanguageController());
    Get.put<MoreController>(_More()).user.value = _user(plan);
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
    picker.chosen = 7;
    unawaited(controller.pickPhoto());
    await tester.pumpAndSettle();
    expect(picker.limit, 4);
    // The other three have no place, and the app says why.
    expect(
      find.text('Your Silver plan includes 5 photos per day.'),
      findsOneWidget,
    );
    expect(api.sent, ['1 photo1.jpg']);
    expect(controller.uploading.value, 'photo');
    await next(tester);
    expect(shown(), [90, 1]);
    expect(controller.uploading.value, 'photo');
    await next(tester);
    expect(shown(), [90, 1, 2]);
    await next(tester);
    await next(tester);
    expect(shown(), [90, 1, 2, 3, 4]);
    expect(api.sent, [for (var i = 1; i <= 4; i++) '1 photo$i.jpg']);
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
    expect(picker.limit, 4);
    await next(tester);
    await next(tester);
    await next(tester);
    expect(shown(), [1, 2, 3, 4]);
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
    await open(tester);
    VideoLength.testLoader = (_) async => null;
    addTearDown(() => VideoLength.testLoader = null);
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

  testWidgets('a video longer than the plan allows is not sent', (
    tester,
  ) async {
    await open(tester);
    final file = File('${Directory.systemTemp.path}/length_test.mp4')
      ..writeAsStringSync('video');
    addTearDown(file.deleteSync);
    addTearDown(() => VideoLength.testLoader = null);
    picker.video = file.path;
    Future<void> pick(int seconds) async {
      VideoLength.testLoader = (_) async => Duration(seconds: seconds);
      await tester.runAsync(() async {
        unawaited(controller.pickVideo());
        await Future<void>.delayed(const Duration(milliseconds: 60));
      });
      await tester.pumpAndSettle();
    }

    // Gold has nothing longer to offer than Silver.
    for (final plan in ['Silver', 'Gold']) {
      Get.find<MoreController>().user.value = _user(plan);
      await pick(200);
      expect(
        find.text('This video is 3:20 long. $plan allows up to 3 minutes.'),
        findsOneWidget,
      );
      expect(find.text('See plans'), findsNothing);
      expect(api.sent, isEmpty);
    }

    // A phone stops a moment after three minutes.
    await pick(181);
    expect(api.lengths, [const Duration(seconds: 181)]);
    await next(tester);
    await close(tester);
  });

  testWidgets('a video is made smaller before it is sent', (tester) async {
    await open(tester);
    final folder = Directory.systemTemp.createTempSync('shrink_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final film = File('${folder.path}/film.mov');
    film.openSync(mode: FileMode.write)
      ..truncateSync(300 * 1024 * 1024)
      ..closeSync();
    final small = File('${folder.path}/small.mp4')..writeAsStringSync('video');
    VideoLength.testLoader = (_) async => const Duration(seconds: 50);
    final done = Completer<File>();
    final asked = <(String, Duration?)>[];
    VideoShrinker.testLoader = (file, length) {
      asked.add((file.path, length));
      return done.future;
    };
    addTearDown(() {
      VideoLength.testLoader = null;
      VideoShrinker.testLoader = null;
    });
    picker.video = film.path;
    unawaited(controller.pickVideo());
    await tester.pumpAndSettle();
    expect(controller.uploading.value, 'video');
    expect(controller.isShrinking.value, isTrue);
    expect(asked, [(film.path, const Duration(seconds: 50))]);
    expect(api.sent, isEmpty);

    // Meanwhile another day can be opened; it knows nothing about it.
    Get.back();
    await tester.pumpAndSettle();
    controller.openMemoryDetail(date: DateTime(2026, 12, 2));
    await tester.pumpAndSettle();
    expect(controller.isShrinking.value, isFalse);
    Get.back();
    await tester.pumpAndSettle();
    controller.openMemoryDetail(date: first);
    await tester.pumpAndSettle();
    expect(controller.isShrinking.value, isTrue);

    done.complete(small);
    await tester.pumpAndSettle();
    expect(controller.isShrinking.value, isFalse);
    // The film alone would be too big.
    expect(api.sent, ['1 ${small.path}']);
    expect(api.lengths, [const Duration(seconds: 50)]);
    await next(tester);
    expect(shown(), [1]);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    // Only the copy goes.
    expect((small.existsSync(), film.existsSync()), (false, true));
    await close(tester);
  });

  testWidgets('a video deleted while it is made smaller is not sent', (
    tester,
  ) async {
    await open(tester);
    VideoLength.testLoader = (_) async => null;
    final done = Completer<File>();
    VideoShrinker.testLoader = (_, _) => done.future;
    addTearDown(() {
      VideoLength.testLoader = null;
      VideoShrinker.testLoader = null;
    });
    controller.noteController.text = 'Text';
    picker.video = 'film.mov';
    unawaited(controller.pickVideo());
    await tester.pumpAndSettle();
    unawaited(controller.deleteMemory());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    done.complete(File('film.mov'));
    await tester.pumpAndSettle();
    expect(api.sent, isEmpty);
    await close(tester);
  });

  group('storage', () {
    const mb = 1024 * 1024;
    const total = 1000 * mb;
    MoreController account() => Get.find<MoreController>();
    void use(int used, {String plan = 'Silver'}) =>
        account().user.value = _user(
          plan,
          storage: StorageSpace(used: used, total: total),
        );

    testWidgets('it says once when it is nearly full', (tester) async {
      await open(tester);
      picker.chosen = 1;
      Future<void> add(int used) async {
        ScaffoldMessenger.of(Get.context!).clearSnackBars();
        api.storage = StorageSpace(used: used, total: total);
        unawaited(controller.pickPhoto());
        await tester.pumpAndSettle();
        await next(tester);
        expect(account().storage!.used, used);
      }

      use(700 * mb);
      await add(799 * mb);
      expect(find.textContaining('of your storage'), findsNothing);
      await add(810 * mb);
      expect(
        find.text('You have used 80% of your storage. 190 MB are still free.'),
        findsOneWidget,
      );
      expect(find.text('See plans'), findsOneWidget);
      await add(820 * mb);
      expect(find.textContaining('of your storage'), findsNothing);
      await add(960 * mb);
      expect(find.textContaining('used 95% of your storage'), findsOneWidget);
      controller.media.clear();
      await add(total);
      expect(find.textContaining('Your storage is full.'), findsOneWidget);
      await close(tester);
    });

    testWidgets('when it is full nothing is added, but written', (
      tester,
    ) async {
      await open(tester);
      use(total);
      picker.chosen = 1;
      for (final add in [
        controller.pickPhoto,
        controller.pickVideo,
        controller.pickAudio,
      ]) {
        ScaffoldMessenger.of(Get.context!).clearSnackBars();
        await add();
        await tester.pumpAndSettle();
        expect(find.textContaining('You can still write'), findsOneWidget);
        expect(find.text('See plans'), findsOneWidget);
      }
      expect(picker.limit, isNull);
      expect(api.sent, isEmpty);
      expect(controller.noteLocked, isFalse);
      // The biggest plan has no bigger one to offer.
      ScaffoldMessenger.of(Get.context!).clearSnackBars();
      use(total, plan: 'Gold');
      await controller.pickPhoto();
      await tester.pumpAndSettle();
      expect(find.text('See plans'), findsNothing);
      await close(tester);
    });

    testWidgets('a file that does not fit is not sent', (tester) async {
      await open(tester);
      use(total - 3 * mb);
      // Five minutes of talking could be more than that.
      await controller.pickAudio();
      await tester.pumpAndSettle();
      expect(find.textContaining('only 3 MB of your storage'), findsOneWidget);
      expect(find.text('Up to 5 minutes'), findsNothing);

      final file = File('${Directory.systemTemp.path}/fits_test.mp4');
      addTearDown(file.deleteSync);
      VideoLength.testLoader = (_) async => null;
      VideoShrinker.testLoader = (file, _) async => file;
      addTearDown(() {
        VideoLength.testLoader = null;
        VideoShrinker.testLoader = null;
      });
      picker.video = file.path;
      for (final (size, fits) in [(3 * mb + 1, false), (3 * mb, true)]) {
        file.openSync(mode: FileMode.write)
          ..truncateSync(size)
          ..closeSync();
        unawaited(controller.pickVideo());
        await tester.pumpAndSettle();
        expect(api.sent, hasLength(fits ? 1 : 0));
        expect(controller.isUploading, fits);
      }
      await next(tester);
      await close(tester);
    });

    testWidgets('removing a file makes room, without another warning', (
      tester,
    ) async {
      await open(tester);
      use(1200 * mb);
      api.days[1] = [const MediaModel(id: 90, kind: 'photo', url: '')];
      controller.media.assignAll(api.days[1]!);
      api.storage = const StorageSpace(used: 1100 * mb, total: total);
      unawaited(controller.removeMedia(controller.media.first));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(account().storage!.used, 1100 * mb);
      expect(find.byType(SnackBar), findsNothing);
      await close(tester);
    });
  });

  testWidgets('a recording that could not be sent is not lost', (tester) async {
    await open(tester);
    final file = File('${Directory.systemTemp.path}/kept_test.m4a')
      ..writeAsStringSync('sound');
    addTearDown(() => file.existsSync() ? file.deleteSync() : null);
    // Files are real: they need real time.
    Future<void> settle() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
    }

    unawaited(controller.pickAudio());
    await tester.pumpAndSettle();
    expect(find.text('Up to 5 minutes'), findsOneWidget);
    Get.back(result: VoiceRecording(file, const Duration(seconds: 7)));
    await tester.pumpAndSettle();
    api.fail = true;
    await next(tester);
    expect(find.text('Recording not sent'), findsOneWidget);
    expect(find.textContaining('1 December, 2026'), findsOneWidget);
    expect(file.existsSync(), isTrue);
    // Only its buttons close it: a tap beside it must not cost the recording.
    await tester.tapAt(const Offset(5, 5));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Recording not sent'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    await next(tester);
    expect(find.text('Recording not sent'), findsOneWidget);

    api.fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(controller.uploading.value, 'audio');
    await next(tester);
    await settle();
    expect(find.text('Recording not sent'), findsNothing);
    expect(shown(), [1]);
    expect(api.lengths, List.filled(3, const Duration(seconds: 7)));
    expect(controller.isUploading, isFalse);
    expect(file.existsSync(), isFalse);
    await close(tester);
  });

  testWidgets('a recording tried again reaches its own day', (tester) async {
    await open(tester);
    final file = File('${Directory.systemTemp.path}/own_day_test.m4a')
      ..writeAsStringSync('sound');
    addTearDown(() => file.existsSync() ? file.deleteSync() : null);
    unawaited(controller.pickAudio());
    await tester.pumpAndSettle();
    Get.back(result: VoiceRecording(file, const Duration(seconds: 7)));
    await tester.pumpAndSettle();
    // The user goes to another day while it is being sent.
    Get.back();
    await tester.pumpAndSettle();
    controller.openMemoryDetail(date: DateTime(2026, 12, 2));
    await tester.pumpAndSettle();
    api.fail = true;
    await next(tester);
    expect(find.textContaining('1 December, 2026'), findsOneWidget);
    api.fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(controller.isUploading, isFalse);
    await next(tester);
    expect(api.days.keys, [1]);
    expect(shown(), isEmpty);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await close(tester);
  });
}
