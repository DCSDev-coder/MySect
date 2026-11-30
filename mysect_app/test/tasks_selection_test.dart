import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysect/mobile_app/files/document_viewer_page.dart';
import 'package:mysect/mobile_app/services/secretary_document_service.dart';
import 'package:mysect/mobile_app/tasks/files_to_submit_page.dart';
import 'package:mysect/mobile_app/tasks/lhdn_stamping_select_page.dart';
import 'package:mysect/mobile_app/tasks/replies_needed_page.dart';
import 'package:mysect/mobile_app/transactions/ssm_filing_detail_page.dart';
import 'package:mysect/mobile_app/transactions/submit_ssm_filing_page.dart';

void main() {
  testWidgets('FilesToSubmitPage lists pending items and opens SubmitSsmFilingPage on tap', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: FilesToSubmitPage()));
    await tester.pumpAndSettle();

    expect(find.text('Files to Submit'), findsOneWidget);
    expect(find.text('Section 68 Annual Return'), findsOneWidget);
    expect(find.text('Tax Estimate (CP204)'), findsOneWidget);

    await tester.tap(find.text('Section 68 Annual Return'));
    await tester.pumpAndSettle();

    expect(find.byType(SubmitSsmFilingPage), findsOneWidget);
  });

  testWidgets('LhdnStampingSelectPage allows selecting files and passes them to SubmitSsmFilingPage', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LhdnStampingSelectPage()));
    await tester.pumpAndSettle();

    expect(find.text('Select Files for LHDN Stamping'), findsOneWidget);
    final firstDoc = SecretaryDocumentService.instance.documents.first;
    expect(find.text(firstDoc.title), findsOneWidget);

    // Tapping the file name opens DocumentViewerPage to inspect the file
    await tester.tap(find.text(firstDoc.title));
    await tester.pumpAndSettle();
    expect(find.byType(DocumentViewerPage), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios));
    await tester.pumpAndSettle();

    // Tapping the checkbox selects the file for stamping
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('1 file selected'), findsOneWidget);

    await tester.tap(find.text('Request Stamping'));
    await tester.pumpAndSettle();

    expect(find.byType(SubmitSsmFilingPage), findsOneWidget);
    expect(
      find.text('${firstDoc.title} (${firstDoc.fileSize})'),
      findsOneWidget,
    );
  });

  testWidgets('RepliesNeededPage shows statutory filing queries without duplicating files reviewed', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RepliesNeededPage()));
    await tester.pumpAndSettle();

    expect(find.textContaining('STATUTORY FILING QUERIES'), findsOneWidget);
    expect(find.textContaining('FILES REVIEWED BY SECRETARY'), findsNothing);
    expect(find.text('Open Thread & Reply to Secretary'), findsNothing);

    await tester.tap(find.text('Secretary Action Needed').first);
    await tester.pumpAndSettle();
    expect(find.byType(SsmFilingDetailPage), findsOneWidget);
  });
}
