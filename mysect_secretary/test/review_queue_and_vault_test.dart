import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretary_app/models/ssm_filing_model.dart';
import 'package:secretary_app/screens/companies/company_documents_folder_page.dart';
import 'package:secretary_app/screens/review_queue/document_intake_queue_tab.dart';
import 'package:secretary_app/services/secretary_filing_service.dart';

void main() {
  testWidgets(
    'DocumentIntakeQueueTab groups SSM tasks by company with Ask More Details, Set Deadline, and Send Task',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: DocumentIntakeQueueTab()),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to SSM Tasks segment in Review Queue
      await tester.tap(find.textContaining('SSM Tasks'));
      await tester.pumpAndSettle();

      expect(find.text('Stamping'), findsOneWidget);
      expect(find.text('Signature'), findsOneWidget);
      expect(find.text('Send Task'), findsOneWidget);
      expect(find.text('Ask Details'), findsWidgets);
      expect(find.text('Remind'), findsWidgets);

      // Tap Remind on first task
      await tester.tap(find.text('Remind').first);
      await tester.pumpAndSettle();
      expect(
        SecretaryFilingService.instance.filings.first.messages.last.text,
        contains('SSM Deadline Reminder'),
      );

      // Open Ask Details on first task and send a request
      await tester.tap(find.text('Ask Details').first);
      await tester.pumpAndSettle();

      expect(find.text('Ask Client for More Details'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField).last,
        'Please upload signed Form 48A.',
      );
      await tester.tap(find.text('Send Request'));
      await tester.pumpAndSettle();

      final updated = SecretaryFilingService.instance.filings.first;
      expect(updated.status, SsmFilingStatus.secretaryReplied);
    },
  );

  testWidgets(
    'SecretaryFilingService.updateFilingDeadline updates task deadline',
    (tester) async {
      final service = SecretaryFilingService.instance;
      final filing = service.filings.first;
      await service.updateFilingDeadline(
        filingId: filing.id,
        deadline: '2026-12-20',
      );
      expect(service.getFilingById(filing.id)?.deadline, '2026-12-20');
    },
  );

  testWidgets(
    'CompanyDocumentsFolderPage lets secretary add vault category like Personal Information under Personal',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: CompanyDocumentsFolderPage(
            companyName: 'Data Center Specialists Sdn Bhd (M)',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Add Category'), findsOneWidget);

      await tester.tap(find.text('Add Category'));
      await tester.pumpAndSettle();

      expect(find.text('Add Vault Category'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Category / Upload Title'),
        'Personal Information',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Add Category'));
      await tester.pumpAndSettle();

      expect(find.text('Personal Information'), findsOneWidget);
      expect(find.textContaining('Requested Vault Categories'), findsOneWidget);
    },
  );
}
