import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretary_app/models/client_document_model.dart';
import 'package:secretary_app/models/ssm_filing_model.dart';
import 'package:secretary_app/screens/submissions/secretary_filing_detail_page.dart';
import 'package:secretary_app/screens/submissions/secretary_submissions_tab.dart';
import 'package:secretary_app/services/secretary_document_service.dart';
import 'package:secretary_app/services/secretary_filing_service.dart';

void main() {
  group('MySect App -> Secretary Parity Tests', () {
    test('SecretaryFilingService supports replies, approval, lodgement, completion, and LHDN stamping', () async {
      final service = SecretaryFilingService.instance;
      final filing = service.filings.first;
      final initialMsgCount = filing.messages.length;

      await service.sendSecretaryReply(
        filingId: filing.id,
        messageText: 'Please provide signed Form 48A.',
        secretaryName: 'Lim Mei Ling (MIA)',
        attachments: ['Form_48A_Template.pdf'],
      );

      final afterReply = service.getFilingById(filing.id)!;
      expect(afterReply.status, SsmFilingStatus.secretaryReplied);
      expect(afterReply.messages.length, initialMsgCount + 1);
      expect(afterReply.messages.last.isFromSecretary, true);
      expect(afterReply.attachedFiles, contains('Form_48A_Template.pdf'));

      await service.requestClientApproval(
        filingId: filing.id,
        secretaryName: 'Lim Mei Ling (MIA)',
        draftFileName: 'Draft_S68_Return.pdf',
      );
      expect(
        service.getFilingById(filing.id)!.status,
        SsmFilingStatus.waitingClientApproval,
      );

      await service.updateStampingStatus(
        filingId: filing.id,
        secretaryName: 'Lim Mei Ling (MIA)',
        status: 'Stamped & Endorsed',
        certNo: 'LHDN-STMP-2026-99999',
      );
      expect(
        service.getFilingById(filing.id)!.stampingCertNo,
        'LHDN-STMP-2026-99999',
      );

      await service.markLodgedToSsm(
        filingId: filing.id,
        secretaryName: 'Lim Mei Ling (MIA)',
        mbrsRef: 'MBRS-2026-77777',
      );
      expect(
        service.getFilingById(filing.id)!.status,
        SsmFilingStatus.lodgedToSsm,
      );

      await service.markCompleted(
        filingId: filing.id,
        secretaryName: 'Lim Mei Ling (MIA)',
        receiptFileName: 'SSM_Official_Receipt.pdf',
      );
      expect(
        service.getFilingById(filing.id)!.status,
        SsmFilingStatus.completed,
      );
    });

    test('SecretaryDocumentService supports document keeping folders, move, rename, issue, and delete', () async {
      final docService = SecretaryDocumentService.instance;
      final issued = await docService.issueDocumentToCompanyVault(
        title: 'Board_Resolution_Test.pdf',
        category: 'Board Resolution',
        folder: 'Corporate',
        companyName: 'Data Center Specialists Sdn Bhd (M)',
        companySsmNo: '202101039281 (1429581-X)',
      );

      expect(issued.effectiveFolder, 'Corporate');
      expect(issued.status, DocumentReviewStatus.approved);

      docService.moveDocument(issued.id, 'Custom Archive');
      expect(
        docService.documents.firstWhere((d) => d.id == issued.id).effectiveFolder,
        'Custom Archive',
      );
      expect(
        docService.getCustomFolderNames(
          companyName: 'Data Center Specialists Sdn Bhd (M)',
        ),
        contains('Custom Archive'),
      );

      docService.renameDocument(issued.id, 'Board_Resolution_Final.pdf');
      expect(
        docService.documents.firstWhere((d) => d.id == issued.id).title,
        'Board_Resolution_Final.pdf',
      );

      docService.deleteDocument(issued.id);
      expect(docService.documents.any((d) => d.id == issued.id), false);
    });

    testWidgets('SecretarySubmissionsTab and SecretaryFilingDetailPage render cleanly', (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(
          home: SecretarySubmissionsTab(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      final firstFiling = SecretaryFilingService.instance.filings.first;
      await tester.pumpWidget(
        MaterialApp(
          home: SecretaryFilingDetailPage(filingId: firstFiling.id),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Secretary Statutory Actions'), findsOneWidget);
      expect(find.text('SSM Statutory Timeline'), findsOneWidget);
      expect(find.textContaining('Client & Secretary Reply Thread'), findsOneWidget);
    });
  });
}
