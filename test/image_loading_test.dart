import 'dart:async';
import 'dart:io';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/services.dart';

import 'package:anamarjorie/core/widgets/image/app_network_image.dart';
import 'package:anamarjorie/core/widgets/image/diary_image_cache.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/widgets/photo_viewer.dart';
// ignore: depend_on_referenced_packages
import 'package:file/local.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';
import 'package:visibility_detector/visibility_detector.dart';

class _DelayedImages extends Fake implements BaseCacheManager {
  final requests = <String>[];
  final pending = <StreamController<FileResponse>>[];

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) {
    requests.add(url);
    final stream = StreamController<FileResponse>();
    pending.add(stream);
    return stream.stream;
  }

  @override
  Future<void> removeFile(String key) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('diary_cache_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => dir.path,
        );
    await GetStorage.init();
  });
  test(
    'thumbnail and display links are separate, including after a heart change',
    () {
      final day = DayModel.fromJson({
        'background_url': 'original',
        'background_thumbnail_url': 'tiny',
        'background_display_url': 'large',
        'banner_display_url': 'banner',
        'entry': {
          'cover_url': 'original_photo',
          'cover_thumbnail_url': 'grid',
          'cover_display_url': 'full',
          'media': [
            {'kind': 'audio', 'url': 'recording'},
            {
              'kind': 'photo',
              'url': 'photo',
              'photo_thumbnail_url': 'strip',
              'photo_display_url': 'large_photo',
            },
          ],
        },
      });
      expect(day.previewUrl, 'tiny');
      expect(day.backgroundUrl, 'large');
      expect(day.bannerUrl, 'banner');
      final entry = day.entry!.copyWith(isFavorite: true);
      expect(entry.thumbnailUrl, 'grid');
      expect(entry.media.first.url, 'recording');
      expect(entry.media.last.previewUrl, 'strip');
      expect(entry.media.last.url, 'large_photo');
      expect(
        EntryModel.fromJson({'background_url': 'legacy'}).thumbnailUrl,
        'legacy',
      );
    },
  );

  test('session and image versions isolate cached files', () {
    final a = DiaryImageCache.key('first', 'photo?v=1');
    expect(a, DiaryImageCache.key('first', 'photo?v=1'));
    expect(a, isNot(DiaryImageCache.key('second', 'photo?v=1')));
    expect(a, isNot(DiaryImageCache.key('first', 'photo?v=2')));
  });

  testWidgets('hidden tabs do not download, visible failure offers retry', (
    tester,
  ) async {
    final detector = VisibilityDetectorController.instance;
    final old = detector.updateInterval;
    detector.updateInterval = Duration.zero;
    final cache = _DelayedImages();
    DiaryImageCache.testCache = cache;
    addTearDown(() {
      detector.updateInterval = old;
      DiaryImageCache.testCache = null;
      for (final stream in cache.pending) {
        stream.close();
      }
    });
    Widget host(int index) => MaterialApp(
      home: Scaffold(
        body: IndexedStack(
          index: index,
          children: const [
            SizedBox.expand(),
            AppNetworkImage(
              url: 'https://example.invalid/test.webp',
              width: 120,
              height: 120,
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(host(0));
    await tester.pump();
    expect(cache.requests, isEmpty);
    await tester.pumpWidget(host(1));
    await tester.pump();
    await tester.pump();
    expect(cache.requests, hasLength(1));
    expect(find.byType(Shimmer), findsOneWidget);
    cache.pending.single.addError(Exception('offline'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(Shimmer), findsNothing);
    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await tester.pump();
    await tester.pump();
    expect(cache.requests, hasLength(2));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a photo over the whole screen shows a spinner while it loads', (
    tester,
  ) async {
    final detector = VisibilityDetectorController.instance;
    final old = detector.updateInterval;
    detector.updateInterval = Duration.zero;
    final cache = _DelayedImages();
    DiaryImageCache.testCache = cache;
    addTearDown(() {
      detector.updateInterval = old;
      DiaryImageCache.testCache = null;
      for (final stream in cache.pending) {
        stream.close();
      }
    });
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PhotoViewer(urls: ['https://example.invalid/full.webp']),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(Shimmer), findsNothing);
    cache.pending.single.addError(Exception('offline'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the small copy shows until the sharp picture is there', (
    tester,
  ) async {
    final detector = VisibilityDetectorController.instance;
    final old = detector.updateInterval;
    detector.updateInterval = Duration.zero;
    final cache = _DelayedImages();
    DiaryImageCache.testCache = cache;
    addTearDown(() {
      detector.updateInterval = old;
      DiaryImageCache.testCache = null;
      for (final stream in cache.pending) {
        stream.close();
      }
    });
    Future<void> arrives(String url) async {
      final file = const LocalFileSystem().file('assets/home_leaves.webp');
      cache.pending[cache.requests.indexOf(url)].add(
        FileInfo(file, FileSource.Online, DateTime(2100), url),
      );
      // Reading and opening a picture takes real time.
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
    }

    Widget page(String? preview) => MaterialApp(
      home: Scaffold(
        body: AppNetworkImage(
          url: 'http://test.local/sharp.webp',
          previewUrl: preview,
          alignment: Alignment.centerRight,
          width: 200,
          height: 400,
        ),
      ),
    );
    double sharpness() =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

    await tester.pumpWidget(page('http://test.local/small.webp'));
    await tester.pump();
    await tester.pump();
    expect(cache.requests.toSet(), {
      'http://test.local/sharp.webp',
      'http://test.local/small.webp',
    });
    expect(find.byType(Shimmer), findsOneWidget);

    await arrives('http://test.local/small.webp');
    expect(find.byType(Shimmer), findsNothing);
    expect(sharpness(), 0);
    // Both show the same part in the same place, so nothing jumps.
    for (final image in tester.widgetList<Image>(find.byType(Image))) {
      expect(
        (image.fit, image.alignment),
        (BoxFit.cover, Alignment.centerRight),
      );
    }

    await arrives('http://test.local/sharp.webp');
    expect(sharpness(), 1);
    expect(tester.takeException(), isNull);

    // The server sends the same link twice while it has no small copy yet.
    await tester.pumpWidget(const SizedBox.shrink());
    imageCache.clear();
    imageCache.clearLiveImages();
    cache.requests.clear();
    cache.pending.clear();
    await tester.pumpWidget(page('http://test.local/sharp.webp'));
    await tester.pump();
    await tester.pump();
    expect(cache.requests, ['http://test.local/sharp.webp']);
    expect(find.byType(Shimmer), findsOneWidget);
    // Without the internet it still offers to try again.
    cache.pending.single.addError(Exception('offline'));
    await tester.pump();
    await tester.pump();
    expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
