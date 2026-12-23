import 'package:anamarjorie/core/constants/language_controller.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/favorite/controllers/favorite_controller.dart';
import 'package:anamarjorie/features/favorite/data/favorite_api.dart';
import 'package:anamarjorie/features/favorite/views/favorite_view.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/widgets/day_card.dart';
import 'package:anamarjorie/features/more/controllers/more_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:visibility_detector/visibility_detector.dart';

class _Language extends LanguageController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _Api extends FavoriteApi {
  _Api(super.api);
  final calls = <(DateTime, bool)>[];
  String note = 'First steps';

  @override
  Future<List<DayModel>> fetchFavorites({bool silent = true}) async => [
    _day(17, note: note),
    _day(16, note: ''),
    _day(15),
  ];

  @override
  Future<void> setFavorite(DateTime date, bool favorite) async =>
      calls.add((date, favorite));
}

class _Memories extends MemoriesController {
  final opened = <(DateTime?, String?)>[];

  @override
  void openMemoryDetail({EntryModel? entry, DateTime? date}) =>
      opened.add((date, entry?.note));

  @override
  // ignore: must_call_super
  void onInit() {}
}

/// A hearted day; [note] null means no memory was saved.
DayModel _day(int day, {String? note}) => DayModel.fromJson({
  'date': '2026-12-$day',
  'quote': 'Quote $day',
  'background_url': 'http://test.local/bg$day.png',
  'background_thumbnail_url': 'http://test.local/bg$day-s.png',
  'is_favorite': true,
  if (note != null)
    'entry': {
      'id': day,
      'date': '2026-12-$day',
      'note': note,
      'cover_url': 'http://test.local/me.png',
      'cover_thumbnail_url': 'http://test.local/me-s.png',
      'background_url': 'http://test.local/bg$day.png',
    },
});

void main() {
  testWidgets('favorites use the same cards as Home, never the user photo', (
    tester,
  ) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    final api = _Api(Get.put(ApiServices(baseUrl: 'http://test.local')));
    Get.put<LanguageController>(_Language());
    Get.lazyPut(() => MoreController());
    final memories = _Memories();
    Get.put<MemoriesController>(memories);
    Get.put(FavoriteController(api: api));
    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: FavoriteView())),
    );
    await tester.pump();

    final cards = tester.widgetList<DayCard>(find.byType(DayCard)).toList();
    expect(cards.map((c) => c.backgroundUrl), [
      for (final day in [17, 16, 15]) 'http://test.local/bg$day-s.png',
    ]);
    // The note, nothing for a memory without one, the quote without a memory.
    expect(cards.map((c) => c.note), ['First steps', '', 'Quote 15']);
    expect(cards.every((c) => c.isFavorite), isTrue);

    // Every card opens the memory page, also a day without a memory.
    await tester.tap(find.text('First steps'));
    await tester.tap(find.text('Quote 15'));
    expect(memories.opened, [
      (DateTime(2026, 12, 17), 'First steps'),
      (DateTime(2026, 12, 15), null),
    ]);

    // Saving a memory updates its card.
    api.note = 'First steps today';
    memories.savedCount.value++;
    await tester.pump();
    await tester.pump();
    expect(find.text('First steps today'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_rounded).first);
    await tester.pump();
    expect(api.calls, [(DateTime(2026, 12, 17), false)]);
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
