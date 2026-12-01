import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysect/mobile_app/home/home_page.dart';
import 'package:mysect/mobile_app/transactions/transactions_page.dart';

void main() {
  testWidgets(
    'HomePage uses standard RefreshIndicator with no top logo',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: HomePage()));
      await tester.pumpAndSettle();

      final logoFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/mysect_logo.png',
      );
      expect(logoFinder, findsNothing);
      expect(find.byType(RefreshIndicator), findsOneWidget);
    },
  );

  testWidgets('Non-home pages keep standard RefreshIndicator circle', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TransactionsPage()));
    await tester.pumpAndSettle();

    expect(find.byType(RefreshIndicator), findsOneWidget);
  });
}
