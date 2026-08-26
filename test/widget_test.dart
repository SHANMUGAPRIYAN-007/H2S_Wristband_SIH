import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:omnitrix/main.dart';

void main() {
  testWidgets('App shell shows Home and switches tabs', (tester) async {
    await tester.pumpWidget(const H2SSafeApp());

    expect(find.text('H2S-SAFE'), findsOneWidget);
    expect(find.text('SITE STATUS'), findsOneWidget);
    expect(find.text('Home'), findsWidgets);

    await tester.tap(find.text('SCAN WRISTBAND'));
    await tester.pump();
    expect(find.text('Scan Wristband'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('SITE STATUS'), findsOneWidget);

    await tester.tap(find.text('Scan'));
    await tester.pump();
    expect(find.text('Scan Wristband'), findsOneWidget);

    await tester.tap(find.text('Workers'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Workers'), findsOneWidget);
  });
}
