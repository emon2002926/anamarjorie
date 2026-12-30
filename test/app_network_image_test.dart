import 'package:anamarjorie/core/widgets/image/app_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('empty url shows the fallback icon', (tester) async {
    await tester.pumpWidget(
      host(
        const AppNetworkImage(
          url: '',
          width: 100,
          height: 100,
          fallbackIcon: Icons.person_rounded,
        ),
      ),
    );
    expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.person_rounded)).size,
      closeTo(55, 0.01),
    );
  });

  testWidgets('null url shows the fallback icon', (tester) async {
    await tester.pumpWidget(
      host(
        const AppNetworkImage(
          url: null,
          width: 60,
          height: 60,
          fallbackIcon: Icons.person_rounded,
        ),
      ),
    );
    expect(find.byIcon(Icons.person_rounded), findsOneWidget);
  });

  testWidgets('without an icon or asset it stays a plain fill', (tester) async {
    await tester.pumpWidget(
      host(const AppNetworkImage(url: '', width: 40, height: 40)),
    );
    expect(find.byType(Icon), findsNothing);
  });
}
