import 'dart:async';

import 'package:anamarjorie/core/widgets/feature/pull_to_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('short pull cancels, full pull refreshes empty content once', (
    tester,
  ) async {
    final request = Completer<void>();
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PullToRefresh.centered(
            onRefresh: () {
              calls++;
              return request.future;
            },
            child: const Text('Empty'),
          ),
        ),
      ),
    );
    final short = await tester.startGesture(const Offset(300, 100));
    await short.moveBy(const Offset(0, 24));
    await short.moveBy(const Offset(0, 25));
    await tester.pump();
    expect(find.text('Pull to refresh'), findsOneWidget);
    await short.up();
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(find.text('Pull to refresh'), findsNothing);

    final full = await tester.startGesture(const Offset(300, 100));
    await full.moveBy(const Offset(0, 30));
    await full.moveBy(const Offset(0, 240));
    await tester.pump();
    expect(find.text('Release to refresh'), findsOneWidget);
    await full.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(calls, 1);
    expect(find.text('Refreshing…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Empty'), findsOneWidget);
    await tester.drag(find.text('Empty'), const Offset(0, 250));
    await tester.pump();
    expect(calls, 1);
    request.complete();
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Refreshing…'), findsNothing);
  });

  testWidgets('retry action works without pulling', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RefreshError(
            onRetry: () async {
              calls++;
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(calls, 1);
  });
}
