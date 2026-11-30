import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysect/mobile_app/files/attention_page.dart';

void main() {
  testWidgets(
    'AttentionPage shows View details affordance and opens feedback dialog on tap',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AttentionPage(),
        ),
      );
      await tester.pumpAndSettle();

      final viewDetailsFinder = find.text('View details');
      expect(viewDetailsFinder, findsWidgets);

      await tester.tap(viewDetailsFinder.first);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
    },
  );
}
