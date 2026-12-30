import 'package:anamarjorie/core/constants/strings/strings_base.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/core/util/app_date.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/data/memories_api.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/widgets/mini_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:visibility_detector/visibility_detector.dart';

class _Api extends MemoriesApi {
  _Api(super.api);
  final months = <String>[];
  bool fail = false;

  @override
  Future<List<EntryModel>> fetchMonth(
    int childId,
    DateTime month, {
    bool silent = true,
  }) async {
    months.add(AppDate.month(month));
    if (fail) throw Exception('offline');
    return month.month == 3
        ? [EntryModel(id: 1, date: DateTime(2025, 3, 20), note: 'First steps')]
        : const [];
  }
}

class _Controller extends MemoriesController {
  _Controller({super.api});

  @override
  // ignore: must_call_super
  void onInit() {}
}

void main() {
  late _Api api;
  late MemoriesController controller;

  Future<void> open(WidgetTester tester) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    addTearDown(Get.reset);
    api = _Api(Get.put(ApiServices(baseUrl: 'http://test.local')));
    controller = Get.put<MemoriesController>(_Controller(api: api));
    controller.childId.value = 1;
    await controller.loadMonth(DateTime(2025, 3));
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: MiniCalendar(controller: controller),
          ),
        ),
      ),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  const noMemory = 'No memory saved this day.';

  testWidgets('a chosen day is forgotten when the month changes', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('20'));
    await tester.pump();
    expect(find.text('First steps'), findsOneWidget);

    // It used to say that 20 March has no memory.
    await tester.tap(find.byTooltip('February 2025'));
    await tester.pumpAndSettle();
    expect(find.text('First steps'), findsNothing);
    expect(find.textContaining(noMemory), findsNothing);
    await tester.tap(find.byTooltip('March 2025'));
    await tester.pumpAndSettle();
    expect(find.textContaining(noMemory), findsNothing);

    // A day that really has none still says so.
    await tester.tap(find.text('19'));
    await tester.pump();
    expect(find.textContaining(noMemory), findsOneWidget);
    await close(tester);
  });

  testWidgets('a month that could not be loaded makes no claims', (
    tester,
  ) async {
    await open(tester);
    api.fail = true;
    await tester.tap(find.byTooltip('February 2025'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20'));
    await tester.pump();
    expect(find.textContaining(noMemory), findsNothing);
    await close(tester);
  });

  testWidgets('the double arrows jump a year, up to the ends', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('March 2024'));
    await tester.pumpAndSettle();
    expect(controller.visibleMonth.value, DateTime(2024, 3));
    // A year earlier does not exist: it stops at the first month.
    await tester.tap(find.byIcon(Icons.keyboard_double_arrow_left_rounded));
    await tester.pumpAndSettle();
    expect(controller.visibleMonth.value, DateTime(2024));
    final requests = api.months.length;
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(api.months, hasLength(requests));
    await close(tester);
  });

  test('dates in both languages', () {
    addTearDown(() => StringsBase.code = 'en');
    final day = DateTime(2025, 12, 23);
    expect(AppDate.friendly(day), 'Tuesday, 23 December 2025');
    expect(AppDate.friendly(day, short: true), 'Tue, 23 December 2025');
    StringsBase.code = 'es';
    expect(AppDate.friendly(day), 'Martes, 23 de diciembre de 2025');
    expect(AppDate.monthTitle(day), 'Diciembre 2025');
    expect(
      '${AppDate.monthShort(day)} ${AppDate.weekdayShort(day)}',
      'Dic Mar',
    );
  });
}
