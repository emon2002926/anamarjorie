import 'package:anamarjorie/core/widgets/image/app_network_image.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/widgets/day_card.dart';
import 'package:anamarjorie/features/memories/widgets/memory_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visibility_detector/visibility_detector.dart';

EntryModel _entry(String note, {bool thumbnail = true}) => EntryModel.fromJson({
  'id': 1,
  'date': '2026-12-17',
  'note': note,
  'cover_url': 'http://test.local/me.png',
  'cover_thumbnail_url': 'http://test.local/me-small.png',
  'background_url': 'http://test.local/day17.png',
  if (thumbnail) 'background_thumbnail_url': 'http://test.local/day17-s.png',
});

void main() {
  setUp(
    () => VisibilityDetectorController.instance.updateInterval = Duration.zero,
  );

  testWidgets('a memory with a photo still shows the day background and note', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var hearts = 0;
    Widget host(EntryModel entry) => MaterialApp(
      home: Center(
        child: SizedBox(
          width: 135,
          height: 135 / DayCard.aspectRatio,
          child: MemoryCard(entry: entry, onFavoriteTap: () => hearts++),
        ),
      ),
    );
    String? image() =>
        tester.widget<AppNetworkImage>(find.byType(AppNetworkImage)).url;

    final note = 'A long bedtime story and a sleepy goodnight. ' * 8;
    await tester.pumpWidget(host(_entry(note).copyWith(isFavorite: true)));
    expect(image(), 'http://test.local/day17-s.png');
    expect(find.text(note), findsOneWidget);
    expect(find.text('17'), findsOneWidget);
    expect(find.text('Dec\nThu'), findsOneWidget);
    // The note starts under the heart.
    final heart = find.byIcon(Icons.favorite_rounded);
    expect(
      tester.getRect(find.text(note)).top,
      greaterThanOrEqualTo(tester.getRect(heart).bottom),
    );
    await tester.tap(heart);
    expect(hearts, 1);

    await tester.pumpWidget(host(_entry('', thumbnail: false)));
    expect(image(), 'http://test.local/day17.png');
    expect(tester.takeException(), isNull);

    // What is inside is counted, never shown.
    const media = [
      MediaModel(id: 1, kind: 'photo', url: 'http://test.local/me.png'),
      MediaModel(id: 2, kind: 'photo', url: 'http://test.local/me2.png'),
      MediaModel(id: 3, kind: 'audio', url: 'http://test.local/a.m4a'),
    ];
    EntryModel with_(String note) => EntryModel(
      id: 1,
      date: DateTime(2026, 12, 17),
      note: note,
      backgroundUrl: 'http://test.local/day17.png',
      media: media,
    );
    await tester.pumpWidget(host(with_('First steps')));
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.byType(AppNetworkImage), findsOneWidget);
    // Without a note the card says it in words instead of looking empty.
    await tester.pumpWidget(host(with_('')));
    expect(find.text('2 photos'), findsOneWidget);
    expect(find.text('1 voice memory'), findsOneWidget);
    expect(find.byIcon(Icons.videocam_outlined), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a low card puts what is inside side by side', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 353,
            // As high as in the list.
            height: 151,
            child: MemoryCard(
              entry: EntryModel(
                id: 1,
                date: DateTime(2026, 12, 17),
                media: const [
                  MediaModel(id: 1, kind: 'photo', url: ''),
                  MediaModel(id: 2, kind: 'video', url: ''),
                  MediaModel(id: 3, kind: 'audio', url: ''),
                ],
              ),
              onTap: () => opened++,
              onFavoriteTap: () {},
            ),
          ),
        ),
      ),
    );
    for (final text in ['1 photo', '1 video', '1 voice memory']) {
      expect(find.text(text), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('1 video'));
    expect(opened, 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
