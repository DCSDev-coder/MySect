import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysect/mobile_app/models/ssm_filing_model.dart';
import 'package:mysect/mobile_app/services/ssm_filing_service.dart';
import 'package:mysect/mobile_app/transactions/ssm_filing_detail_page.dart';

void main() {
  testWidgets(
    'SsmFilingDetailPage shows Submit Uploaded File button for secretaryReplied and submits uploaded file',
    (WidgetTester tester) async {
      final service = SsmFilingService.instance;
      const filingId = 'SSM-02';
      final filing = service.filings.firstWhere((f) => f.id == filingId);
      expect(filing.status, SsmFilingStatus.secretaryReplied);

      await tester.pumpWidget(
        const MaterialApp(
          home: SsmFilingDetailPage(filingId: filingId),
        ),
      );
      await tester.pumpAndSettle();

      final submitFinder = find.text('Submit Uploaded File');
      await tester.scrollUntilVisible(
        submitFinder,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(submitFinder);
      await tester.pumpAndSettle();
      expect(submitFinder, findsOneWidget);

      // Tapping Submit before uploading a file shows validation message
      await tester.tap(submitFinder);
      await tester.pump();
      expect(
        find.text('Please upload the requested file first.'),
        findsOneWidget,
      );
      expect(filing.status, SsmFilingStatus.secretaryReplied);

      // Remove the validation SnackBar so it doesn't obscure the bottom of the viewport
      ScaffoldMessenger.of(
        tester.element(find.byType(Scaffold)),
      ).removeCurrentSnackBar();
      await tester.pumpAndSettle();

      // Upload the requested file, then tap Submit Uploaded File
      service.attachFilesToFiling(filingId, ['Signed_Form_48A.pdf (Files)']);
      await tester.pumpAndSettle();

      await tester.ensureVisible(submitFinder);
      await tester.pumpAndSettle();
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();

      expect(filing.status, SsmFilingStatus.waitingSecretaryReview);
      expect(submitFinder, findsNothing);
    },
  );
}
