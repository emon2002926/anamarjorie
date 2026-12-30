import 'dart:async';
import 'dart:io';

import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/widgets/image/app_network_image.dart';
import 'package:anamarjorie/features/auth/models/plan_model.dart';
import 'package:anamarjorie/features/auth/models/user_model.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/data/memories_api.dart';
import 'package:anamarjorie/features/memories/data/note_drafts.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/models/diary_page.dart';
import 'package:anamarjorie/features/memories/views/memory_detail_view.dart';
import 'package:anamarjorie/features/memories/widgets/video_player_page.dart';
import 'package:anamarjorie/features/more/controllers/more_controller.dart';
import 'package:anamarjorie/features/more/views/subscription_pricing_view.dart';
import 'package:anamarjorie/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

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

class _Api extends MemoriesApi {
  _Api(super.api);
  final saved = <String>[];
  final deleted = <int>[];
  bool fail = false;

  /// While set, saving waits for it.
  Completer<void>? gate;
  List<MediaModel> media = const [];

  /// What the server has.
  String note = 'Old note';

  @override
  Future<DayModel> fetchDay(DiaryPage page, {bool silent = false}) async =>
      DayModel(
        date: page.day,
        entry: EntryModel(id: 1, date: page.day, note: note, media: media),
      );

  @override
  Future<EntryModel> saveNote(DiaryPage page, String note) async {
    await gate?.future;
    if (fail) throw Exception('offline');
    saved.add(note);
    this.note = note;
    return EntryModel(id: 1, date: page.day, note: note, media: media);
  }

  /// What the server answers after a file is removed.
  String noteLeft = '';

  @override
  Future<EntryModel> deleteMedia(int mediaId) async {
    deleted.add(mediaId);
    media = [
      for (final m in media)
        if (m.id != mediaId) m,
    ];
    return EntryModel(id: 0, date: DateTime(2026, 12, 17), note: noteLeft);
  }
}

class _Picker extends Fake implements ImagePicker {
  int opened = 0;

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    opened++;
    return const [];
  }

  @override
  Future<XFile?> pickVideo({
    required ImageSource source,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    Duration? maxDuration,
  }) async {
    opened++;
    return null;
  }
}

class _Video extends VideoPlayerController {
  _Video(super.url, {this.fail = false}) : super.networkUrl();
  final bool fail;
  final calls = <String>[];

  @override
  Future<void> initialize() async {
    if (fail) throw Exception('gone');
    value = value.copyWith(
      isInitialized: true,
      duration: const Duration(seconds: 5),
      size: const Size(320, 240),
    );
  }

  @override
  Future<void> play() async {
    calls.add('play');
    value = value.copyWith(isPlaying: true);
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    value = value.copyWith(isPlaying: false);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('memory_leave_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    await GetStorage.init();
  });
  setUp(() => GetStorage().erase());

  final day = DateTime(2026, 12, 17);
  final page = DiaryPage(1, day);
  late _Api api;
  late _Picker picker;
  late MemoriesController controller;

  Future<void> open(WidgetTester tester) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    api = _Api(Get.put(ApiServices(baseUrl: 'http://test.local')));
    picker = _Picker();
    controller = Get.put<MemoriesController>(
      _Memories(api: api, picker: picker),
    );
    await tester.pumpWidget(
      GetMaterialApp(
        home: const Scaffold(body: Text('Grid')),
        getPages: [
          GetPage(
            name: AppRoutes.memoryDetail,
            page: () => const MemoryDetailView(),
          ),
          GetPage(
            name: AppRoutes.subscriptionPricing,
            page: () => const SubscriptionPricingView(),
          ),
        ],
      ),
    );
    controller.childId.value = 1;
    controller.openMemoryDetail(date: day);
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  final editor = find.byType(MemoryDetailView);
  final question = find.text('Delete this memory?');
  final back = find.byTooltip('Back');
  final words = find.byType(TextField);

  /// Waits for the pause in the typing after which the page saves itself.
  Future<void> pause(WidgetTester tester) async {
    await tester.pump(MemoriesController.autosaveDelay);
    await tester.pump();
  }

  Future<void> choose(WidgetTester tester, String action) async {
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
  }

  testWidgets('removing the last photo removes an empty memory', (
    tester,
  ) async {
    const photo = MediaModel(id: 9, kind: 'photo', url: '');
    for (final (note, left) in [('', 0), ('Text', 1)]) {
      await open(tester);
      api.noteLeft = note;
      controller.visibleMonth.value = DateTime(2026, 12);
      controller.memories.assignAll([
        EntryModel(id: 1, date: day, media: const [photo]),
      ]);
      controller.removeMedia(photo);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(controller.memories.length, left);
      expect(controller.isNewMemory.value, left == 0);
      expect(controller.savedCount.value, 1);
      await close(tester);
      Get.reset();
    }
  });

  testWidgets('BACK leaves at once and sends nothing when nothing changed', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(words, 'Old note ');
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(question, findsNothing);
    expect(editor, findsNothing);
    await close(tester);
    expect(api.saved, isEmpty);
  });

  testWidgets('leaving during a save that then fails loses nothing', (
    tester,
  ) async {
    await open(tester);
    controller.visibleMonth.value = DateTime(2026, 12);
    api.gate = Completer<void>();
    await tester.enterText(words, 'Old note and she laughed');
    await pause(tester);
    expect(find.text('Saving…'), findsOneWidget);

    // The page does not make the user wait.
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(editor, findsNothing);

    api.fail = true;
    api.gate!.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('kept on this phone'), findsOneWidget);
    expect(NoteDrafts.of(page)?.note, 'Old note and she laughed');
    // The grid shows what the user wrote, not the older text.
    expect(controller.memories.single.note, 'Old note and she laughed');

    // Back on the page the words are there, and are sent again.
    api
      ..fail = false
      ..gate = null;
    controller.openMemoryDetail(date: day, childId: 1);
    await tester.pumpAndSettle();
    expect(controller.noteController.text, 'Old note and she laughed');
    expect(api.saved, ['Old note and she laughed']);
    expect(find.text('Saved'), findsOneWidget);
    expect(NoteDrafts.all(), isEmpty);
    await close(tester);
  });

  testWidgets('without a connection the page keeps the text and tries again', (
    tester,
  ) async {
    await open(tester);
    api.fail = true;
    await tester.enterText(words, 'New words');
    await pause(tester);
    expect(find.text('Kept on this phone'), findsOneWidget);
    expect(editor, findsOneWidget);

    api.fail = false;
    await tester.pump(MemoriesController.retryDelay);
    await tester.pump();
    expect(api.saved, ['New words']);
    expect(find.text('Saved'), findsOneWidget);
    await close(tester);
  });

  testWidgets('an older text never replaces a newer one', (tester) async {
    await open(tester);
    api.gate = Completer<void>();
    await tester.enterText(words, 'One');
    await pause(tester);
    await tester.enterText(words, 'One two');
    await pause(tester);
    expect(find.text('Saving…'), findsOneWidget);
    // Even back to the text the server had at first.
    await tester.enterText(words, 'Old note');
    await pause(tester);
    api.gate!.complete();
    await tester.pumpAndSettle();
    expect(api.saved.last, 'Old note');
    expect(api.note, 'Old note');
    expect(find.text('Saved'), findsOneWidget);
    expect(NoteDrafts.all(), isEmpty);
    await close(tester);
  });

  testWidgets('a wiped page asks before the memory goes', (tester) async {
    await open(tester);
    // The arrow and the phone's back button both ask. Keeping it brings the
    // words back.
    for (final leave in [
      () => tester.tap(back),
      () async => tester.binding.handlePopRoute(),
    ]) {
      await tester.enterText(words, ' ');
      await pause(tester);
      expect(api.saved, isEmpty);
      await leave();
      await tester.pumpAndSettle();
      expect(question, findsOneWidget);
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();
      expect(editor, findsOneWidget);
      expect(controller.noteController.text, 'Old note');
    }

    await tester.enterText(words, '');
    await tester.pump();
    await tester.tap(back);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(api.saved, ['']);
    expect(editor, findsNothing);
    expect(find.text('Memory deleted.'), findsOneWidget);
    await close(tester);
  });

  testWidgets('Delete this memory removes the note and every file', (
    tester,
  ) async {
    await open(tester);
    api.media = const [
      MediaModel(id: 7, kind: 'photo', url: ''),
      MediaModel(id: 8, kind: 'audio', url: ''),
    ];
    await controller.retryDay();
    await tester.pumpAndSettle();
    controller.visibleMonth.value = DateTime(2026, 12);
    controller.memories.assignAll([
      EntryModel(id: 1, date: day, note: 'Old note', media: api.media),
    ]);

    await choose(tester, 'Delete this memory');
    expect(question, findsOneWidget);
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(api.saved, isEmpty);

    await choose(tester, 'Delete this memory');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(api.saved, ['']);
    expect(api.deleted, [7, 8]);
    expect(controller.memories, isEmpty);
    expect(editor, findsNothing);
    await close(tester);
  });

  testWidgets('Undo changes brings back the text of before', (tester) async {
    await open(tester);
    await tester.enterText(words, 'Something else');
    await pause(tester);
    expect(api.saved, ['Something else']);
    await choose(tester, 'Undo changes');
    expect(controller.noteController.text, 'Old note');
    await pause(tester);
    expect(api.saved.last, 'Old note');
    await close(tester);
  });

  test('a day changed on another phone keeps both texts', () {
    final draft = NoteDraft(page: page, note: 'Mine', base: 'Old');
    expect(draft.mergedWith('Old'), 'Mine');
    expect(draft.mergedWith(''), 'Mine');
    expect(draft.mergedWith('Mine'), 'Mine');
    expect(draft.mergedWith('Theirs'), 'Theirs\n\nMine');
  });

  testWidgets('notes left on this phone are sent later, not over newer text', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(back);
    await tester.pumpAndSettle();
    NoteDrafts.save(page, 'Mine', base: 'Old note');
    api.note = 'Theirs';
    await controller.sendDrafts();
    expect(api.saved, ['Theirs\n\nMine']);
    expect(NoteDrafts.all(), isEmpty);
    await close(tester);
  });

  testWidgets('the picture stays the same size when the keyboard opens', (
    tester,
  ) async {
    await open(tester);
    Rect picture() => tester.getRect(find.byType(AppNetworkImage).first);
    final before = picture();
    expect(before.size, const Size(412, 915));
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pump();
    expect(find.text('Done'), findsOneWidget);
    expect(tester.getRect(find.text('Done')).bottom, lessThan(915 - 320));
    expect(picture(), before);
    await close(tester);
  });

  testWidgets('the plan limit is explained before a file is chosen', (
    tester,
  ) async {
    await open(tester);
    final more = Get.put<MoreController>(_More());
    // Plan not known yet: the server decides.
    await controller.pickVideo();
    expect(picker.opened, 1);

    more.user.value = const UserModel(id: 1, fullName: 'Mom', email: 'm@e.c');
    await controller.pickVideo();
    await tester.pump();
    expect(
      find.text('Videos are not included in your Basic plan.'),
      findsOneWidget,
    );
    // It must not cover the buttons.
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.getRect(find.byType(SnackBar)).bottom,
      lessThanOrEqualTo(
        tester.getRect(find.byIcon(Icons.photo_camera_outlined)).top,
      ),
    );
    await controller.pickPhoto();
    expect(picker.opened, 2);

    controller.media.add(const MediaModel(id: 1, kind: 'photo', url: ''));
    await controller.pickPhoto();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('Your Basic plan includes 1 photo per day.'),
      findsOneWidget,
    );
    expect(picker.opened, 2);

    more.user.value = const UserModel(
      id: 1,
      fullName: 'Mom',
      email: 'm@e.c',
      plan: PlanModel(
        id: 'Silver',
        name: 'Silver',
        price: 5,
        maxPhotos: 5,
        maxVideos: 1,
      ),
    );
    await controller.pickPhoto();
    await controller.pickVideo();
    expect(picker.opened, 4);
    await close(tester);
  });

  testWidgets('a limit shows the way to the next plan that allows more', (
    tester,
  ) async {
    await open(tester);
    final more = Get.put<MoreController>(_More());
    UserModel on(String plan) => UserModel(
      id: 1,
      fullName: 'Mom',
      email: 'm@e.c',
      planTesting: true,
      plan: PlanModel.tiers.firstWhere((p) => p.id == plan),
    );
    more.user.value = on('Basic');
    // The page was there before the plan was known.
    controller.media.refresh();
    await tester.pump();
    // The button says which plan has videos; the user has none.
    expect(find.text('Silver'), findsOneWidget);
    expect(find.text('0 of 1'), findsNWidgets(2));

    controller.noteController.text = 'Still here';
    await controller.pickVideo();
    await tester.pumpAndSettle();
    expect(
      find.text('Videos are not included in your Basic plan.'),
      findsOneWidget,
    );
    await tester.tap(find.text('See plans'));
    await tester.pumpAndSettle();
    expect(find.byType(SubscriptionPricingView), findsOneWidget);
    expect(more.selectedPlan.id, 'Silver');

    // After switching, the page of the day is as it was, with more room.
    more.user.value = on('Gold');
    await tester.pumpAndSettle();
    await tester.tap(back.last);
    await tester.pumpAndSettle();
    expect(controller.noteController.text, 'Still here');
    expect(find.text('0 of 20'), findsOneWidget);
    expect(find.text('0 of 3'), findsOneWidget);
    expect(find.text('0 of 10'), findsOneWidget);

    // The biggest plan has nothing to offer.
    controller.media.assignAll([
      for (var id = 1; id <= 10; id++)
        MediaModel(id: id, kind: 'audio', url: ''),
    ]);
    await controller.pickAudio();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('Your Gold plan includes 10 voice recordings per day.'),
      findsOneWidget,
    );
    expect(find.text('See plans'), findsNothing);

    // More than a smaller plan allows stays, and nothing is added.
    more.user.value = on('Basic');
    await controller.pickAudio();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(controller.media, hasLength(10));
    // How many there are, not "10 of 1".
    expect(find.text('10 of 1'), findsNothing);
    expect(find.text('10'), findsNWidgets(2));
    expect(find.text('See plans'), findsOneWidget);
    // A message with a button goes away by itself too.
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('See plans'), findsNothing);
    await close(tester);
  });

  testWidgets('a saved video plays, and a broken one can be retried', (
    tester,
  ) async {
    await open(tester);
    final videos = <_Video>[];
    VideoPlayerPage.testController = (url) {
      videos.add(_Video(url, fail: videos.isEmpty));
      return videos.last;
    };
    addTearDown(() => VideoPlayerPage.testController = null);
    controller.media.add(
      const MediaModel(id: 3, kind: 'video', url: 'http://test.local/v.mp4'),
    );
    controller.showMedia(kind: 'video');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Could not play this video.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(videos.last.dataSource, 'http://test.local/v.mp4');
    expect(videos.last.calls, ['play']);
    expect(find.text('0:00 / 0:05'), findsOneWidget);
    await tester.tapAt(const Offset(206, 450));
    await tester.pump();
    expect(videos.last.calls, ['play', 'pause']);

    await tester.tap(find.byType(CloseButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(VideoPlayerPage), findsNothing);
    expect(editor, findsOneWidget);
    await close(tester);
  });
}
