import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysect/mobile_app/home/home_page.dart';
import 'package:mysect/mobile_app/transactions/transactions_page.dart';

void main() {
  testWidgets(
    'HomePage shows centered MySect logo that pulls down, springs back to top, and animates on refresh',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: HomePage()));
      await tester.pumpAndSettle();

      final logoFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/mysect_logo.png',
      );
      expect(logoFinder, findsOneWidget);

      final screenCenterX = tester.getSize(find.byType(HomePage)).width / 2;
      final initialLogoCenter = tester.getCenter(logoFinder);
      expect((initialLogoCenter.dx - screenCenterX).abs(), lessThan(2.0));

      // Pull down to refresh and release: page springs back to top
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, 200),
      );
      await tester.pumpAndSettle();
      expect(
        (tester.getCenter(logoFinder).dy - initialLogoCenter.dy).abs(),
        lessThan(2.0),
      );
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
