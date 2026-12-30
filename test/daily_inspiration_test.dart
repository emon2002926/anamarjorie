import 'dart:ui' as ui;

import 'package:anamarjorie/core/constants/app_colors.dart';
import 'package:anamarjorie/core/constants/language_controller.dart';
import 'package:anamarjorie/core/constants/strings/strings_base.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/util/app_date.dart';
import 'package:anamarjorie/features/daily_inspiration/controllers/daily_inspiration_controller.dart';
import 'package:anamarjorie/features/daily_inspiration/data/daily_inspiration_api.dart';
import 'package:anamarjorie/features/daily_inspiration/models/photo_mood.dart';
import 'package:anamarjorie/features/daily_inspiration/views/daily_inspiration_view.dart';
import 'package:anamarjorie/features/daily_inspiration/widgets/day_photo.dart';
import 'package:anamarjorie/features/daily_inspiration/widgets/day_prints.dart';
import 'package:anamarjorie/features/daily_inspiration/widgets/falling_petals.dart';
import 'package:anamarjorie/features/daily_inspiration/widgets/quote_lines.dart';
import 'package:anamarjorie/features/favorite/data/favorite_api.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _Language extends LanguageController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

/// Pages from today back, each with its own photo.
class _Api extends DailyInspirationApi {
  _Api(super.api, {this.days = 9, this.quote});

  final int days;
  final String? quote;
  bool fails = false;

  @override
  Future<List<DayModel>> fetchMonth(
    DateTime month, {
    bool silent = true,
  }) async {
    if (fails) throw Exception('offline');
    return [
      for (var i = 0; i < days; i++)
        DayModel.fromJson({
          'date': AppDate.iso(_daysAgo(i)),
          'quote': quote ?? 'Quote $i',
          'background_url': 'http://test.local/inspiration$i.png',
          'background_display_url': 'http://test.local/inspiration$i.webp',
          'background_thumbnail_url': 'http://test.local/small$i.webp',
          // The memory of the day has its own background.
          'entry': {
            'id': i,
            'date': AppDate.iso(_daysAgo(i)),
            'note': 'Note',
            'background_url': 'http://test.local/memory$i.png',
          },
        }),
    ];
  }
}

class _Favorites extends FavoriteApi {
  _Favorites(super.api);

  final calls = <(DateTime, bool)>[];
  bool fails = false;

  @override
  Future<void> setFavorite(DateTime date, bool favorite, {int? childId}) async {
    expect(childId, isNull, reason: 'the heart of the inspiration');
    if (fails) throw Exception('offline');
    calls.add((date, favorite));
  }
}

DateTime _daysAgo(int days) {
  final today = AppDate.today();
  return DateTime(today.year, today.month, today.day - days);
}

void main() {
  late _Favorites favorites;

  /// Lets [ms] pass. The page never stands still, so it cannot be waited for.
  Future<void> pass(WidgetTester tester, [int ms = 2000]) async {
    for (var i = 0; i < ms; i += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<DailyInspirationController> open(
    WidgetTester tester, {
    _Api Function(ApiServices)? api,
    Size size = const Size(412, 892),
    double text = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(Get.reset);
    final server = Get.put(ApiServices(baseUrl: 'http://test.local'));
    Get.put<LanguageController>(_Language());
    favorites = _Favorites(server);
    final controller = Get.put(
      DailyInspirationController(
        api: (api ?? _Api.new)(server),
        favoriteApi: favorites,
      ),
    );
    await tester.pumpWidget(const GetMaterialApp(home: DailyInspirationView()));
    await pass(tester);
    return controller;
  }

  String photo(WidgetTester tester) =>
      tester.widget<DayPhoto>(find.byType(DayPhoto)).item.backgroundUrl;

  Finder print(int daysAgo) => find.descendant(
    of: find.byType(DayPrints),
    matching: find.text(daysAgo == 0 ? 'Today' : '${_daysAgo(daysAgo).day}'),
  );

  group('the page', () {
    testWidgets('shows every day with its own quote and photo', (tester) async {
      await open(tester);
      expect(find.text('Quote 0'), findsOneWidget);
      expect(find.text(AppDate.weekday(_daysAgo(0))), findsOneWidget);
      expect(find.text(AppDate.monthName(_daysAgo(0))), findsOneWidget);
      expect(photo(tester), 'http://test.local/inspiration0.webp');

      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await pass(tester);
      expect(find.text('Quote 1'), findsOneWidget);
      expect(find.text('Quote 0'), findsNothing);
      expect(photo(tester), 'http://test.local/inspiration1.webp');
    });

    testWidgets('a tap on a print opens that day', (tester) async {
      final controller = await open(tester);
      await tester.tap(print(1));
      await pass(tester);
      expect(find.text('Quote 1'), findsOneWidget);

      // Further away: straight there, without the days in between.
      final seen = <int>[];
      controller.currentIndex.listen(seen.add);
      await tester.tap(print(5));
      await pass(tester);
      expect(seen, [5]);
      expect(find.text('Quote 5'), findsOneWidget);
      expect(photo(tester), 'http://test.local/inspiration5.webp');
    });

    testWidgets('has no prints on the first day of the month', (tester) async {
      await open(tester, api: (server) => _Api(server, days: 1));
      expect(find.text('Quote 0'), findsOneWidget);
      expect(find.byType(DayPrints), findsNothing);
    });

    testWidgets('the heart is saved, and taken back when that fails', (
      tester,
    ) async {
      final controller = await open(tester);
      final heart = find.byIcon(Icons.favorite_border_rounded);
      await tester.tap(heart);
      await pass(tester);
      expect(favorites.calls, [(_daysAgo(0), true)]);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite_rounded));
      await pass(tester);
      favorites.fails = true;
      await tester.tap(heart);
      await pass(tester);
      expect(favorites.calls, hasLength(2));
      expect(controller.items.first.isLiked.value, isFalse);
    });

    testWidgets('shows the quote of Home while the days are loading', (
      tester,
    ) async {
      final today = DayModel(date: _daysAgo(0), quote: 'At home');
      Get.routing.args = today;
      addTearDown(() => Get.routing.args = null);
      final controller = await open(
        tester,
        api: (server) => _Api(server)..fails = true,
      );
      expect(find.text('At home'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
    });

    testWidgets('says so when there is nothing to show', (tester) async {
      await open(tester, api: (server) => _Api(server, days: 0));
      expect(find.text('No inspiration to show yet.'), findsOneWidget);
    });

    testWidgets('pages that could not be loaded can be asked for again', (
      tester,
    ) async {
      late _Api api;
      await open(tester, api: (server) => api = _Api(server)..fails = true);
      expect(find.text('Could not load the inspiration.'), findsOneWidget);
      api.fails = false;
      await tester.tap(find.text('Try again'));
      await pass(tester);
      expect(find.text('Quote 0'), findsOneWidget);
    });

    testWidgets('stays still when the phone asks for less motion', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await open(tester);
      expect(find.byType(FallingPetals), findsNothing);
      expect(find.text('Quote 0'), findsOneWidget);
    });

    final long = List.filled(50, 'mother').join(' '); // 300 letters and more
    for (final (name, size, text) in [
      ('a small phone', const Size(320, 568), 1.0),
      ('very large text', const Size(360, 640), 2.0),
      ('a tablet', const Size(820, 1180), 1.0),
    ]) {
      testWidgets('has room for a long quote on $name', (tester) async {
        await open(
          tester,
          api: (server) => _Api(server, quote: long),
          size: size,
          text: text,
        );
        expect(tester.takeException(), isNull);
        // Never under the prints, also when it has to be scrolled.
        expect(
          tester.getBottomLeft(find.byType(PageView)).dy,
          lessThanOrEqualTo(tester.getTopLeft(find.byType(DayPrints)).dy),
        );
      });
    }

    testWidgets('speaks Spanish', (tester) async {
      StringsBase.code = 'es';
      addTearDown(() => StringsBase.code = 'en');
      await open(tester);
      expect(find.text('Hoy'), findsOneWidget);
      expect(find.text(AppDate.monthName(_daysAgo(0))), findsOneWidget);
    });
  });

  group('the lines of a quote', () {
    // In tests every letter is as wide as it is high.
    List<String> lines(
      String quote, {
      double width = 160,
      double height = 400,
    }) => quoteLines(
      quote,
      style: const TextStyle(fontSize: 10, height: 1),
      smallest: 5,
      box: Size(width, height),
      scaler: TextScaler.noScaling,
    ).lines;

    test('are about as long as each other', () {
      expect(lines('Slow down and notice the magic in ordinary days.'), [
        'Slow down and',
        'notice the magic',
        'in ordinary days.',
      ]);
      expect(lines('Be kind'), ['Be kind']);
    });

    test('keep every word, in order', () {
      const quote = 'You do not have to be perfect to be the most important.';
      for (var width = 60.0; width < 600; width += 35) {
        expect(lines(quote, width: width).join(' '), quote);
      }
    });

    test('break where the admin pressed Enter', () {
      expect(lines('Be here.\n\nBe kind. '), ['Be here.', 'Be kind.']);
      expect(lines('  '), isEmpty);
    });

    test('get smaller letters when there is little room', () {
      double size(Size box) => quoteLines(
        List.filled(20, 'word').join(' '),
        style: const TextStyle(fontSize: 30, height: 1),
        smallest: 12,
        box: box,
        scaler: TextScaler.noScaling,
      ).style.fontSize!;
      expect(size(const Size(300, 1000)), greaterThan(24));
      expect(size(const Size(300, 150)), lessThan(24));
      expect(size(const Size(300, 10)), 12);
    });
  });

  group('the colours of a photo', () {
    const phone = Size(412, 892);

    /// A picture of [size], drawn by [paint].
    Future<ui.Image> draw(Size size, void Function(Canvas, Rect) paint) {
      final recorder = ui.PictureRecorder();
      paint(Canvas(recorder), Offset.zero & size);
      return recorder.endRecording().toImage(
        size.width.round(),
        size.height.round(),
      );
    }

    double contrast(Color a, Color b) {
      final light = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (light[1] + 0.05) / (light[0] + 0.05);
    }

    testWidgets('keep the words readable on every brightness', (tester) async {
      await tester.runAsync(() async {
        for (var grey = 0; grey <= 255; grey += 15) {
          final color = Color.fromARGB(255, grey, grey, grey);
          final mood = await PhotoMood.of(
            await draw(phone, (c, _) => c.drawColor(color, BlendMode.src)),
            phone,
          );
          final behind = Color.alphaBlend(mood.shade, color);
          expect(contrast(mood.ink, behind), greaterThan(4.5), reason: '$grey');
          expect(
            contrast(mood.accent, behind),
            greaterThan(4.5),
            reason: '$grey',
          );
        }
      });
    });

    testWidgets('leave a painting on light paper as it is', (tester) async {
      await tester.runAsync(() async {
        // Colourful along the edges, empty in the middle.
        final painting = await draw(const Size(1024, 1536), (canvas, page) {
          canvas
            ..drawRect(page, Paint()..color = const Color(0xFFB0305A))
            ..drawRect(
              const Rect.fromLTRB(240, 60, 790, 1500),
              Paint()..color = const Color(0xFFFBEEE0),
            );
        });
        final mood = await PhotoMood.of(painting, phone);
        expect(mood.shade.a, 0);
        expect(mood.ink, AppColors.textPrimary);
        // The petals take the colour of the flowers.
        expect(HSVColor.fromColor(mood.petals.first).hue, closeTo(340, 12));
      });
    });

    testWidgets('give a night sky light letters and light phone icons', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final night = await draw(
          phone,
          (c, _) => c.drawColor(const Color(0xFF10142C), BlendMode.src),
        );
        final mood = await PhotoMood.of(night, phone);
        expect(mood.ink, AppColors.paper);
        expect((mood.isTopDark, mood.isBottomDark), (true, true));
        expect(mood.petals, PhotoMood.paper.petals);
      });
    });

    testWidgets('follow the part of the photo that is shown', (tester) async {
      await tester.runAsync(() async {
        // Day on the left, night on the right: a phone shows one of them.
        final wide = await draw(const Size(1200, 800), (canvas, size) {
          canvas
            ..drawColor(const Color(0xFFFFF4E6), BlendMode.src)
            ..drawRect(
              Rect.fromLTRB(600, 0, size.width, size.height),
              Paint()..color = const Color(0xFF10142C),
            );
        });
        Future<Color> ink(Alignment focus) async =>
            (await PhotoMood.of(wide, phone, focus: focus)).ink;
        expect(await ink(Alignment.centerLeft), AppColors.textPrimary);
        expect(await ink(Alignment.centerRight), AppColors.paper);
      });
    });
  });
}
