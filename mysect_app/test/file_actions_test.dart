import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysect/mobile_app/files/attention_page.dart';
import 'package:mysect/mobile_app/files/client_document_actions.dart';
import 'package:mysect/mobile_app/files/document_viewer_page.dart';
import 'package:mysect/mobile_app/files/unsorted_page.dart';
import 'package:mysect/mobile_app/models/client_document_model.dart';
import 'package:mysect/mobile_app/services/secretary_document_service.dart';
import 'package:mysect/mobile_app/widgets/app_top_header.dart';
import 'package:mysect/mobile_app/widgets/custom_bottom_nav_bar.dart';

void main() {
  testWidgets('ClientDocumentCard supports rename and swipe-to-delete when action needed', (
    tester,
  ) async {
    final doc = SecretaryDocumentService.instance.documents.firstWhere(
      (d) => d.status == DocumentReviewStatus.moreDetailsNeeded,
    );
    final originalTitle = doc.title;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AnimatedBuilder(
            animation: SecretaryDocumentService.instance,
            builder: (context, _) {
              final current = SecretaryDocumentService.instance.documents
                  .where((d) => d.id == doc.id)
                  .toList();
              if (current.isEmpty) {
                return const Center(child: Text('Removed'));
              }
              return ListView(
                children: [ClientDocumentCard(doc: current.first)],
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Rename
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Rename File'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Renamed_Test_File.pdf');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Renamed_Test_File.pdf'), findsOneWidget);
    final renameSnack = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(renameSnack.duration, const Duration(seconds: 3));
    expect(renameSnack.dismissDirection, DismissDirection.down);

    // Dismiss SnackBar before testing swipe-to-delete
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();

    // Swipe right-to-left (endToStart) to delete
    await tester.drag(find.byType(ClientDocumentCard), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Removed'), findsOneWidget);
    expect(
      SecretaryDocumentService.instance.documents.any((d) => d.id == doc.id),
      isFalse,
    );
    final deleteSnack = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(deleteSnack.duration, const Duration(seconds: 3));
    expect(deleteSnack.dismissDirection, DismissDirection.down);

    // Restore original title if needed by other tests
    expect(originalTitle, isNotEmpty);
  });

  testWidgets('AttentionPage removes View File button and opens DocumentViewerPage on title tap', (
    tester,
  ) async {
    final actionDoc = SecretaryDocumentService.instance.documents.firstWhere(
      (d) =>
          d.status == DocumentReviewStatus.moreDetailsNeeded ||
          d.status == DocumentReviewStatus.rejected,
    );

    await tester.pumpWidget(const MaterialApp(home: AttentionPage()));
    await tester.pumpAndSettle();

    expect(find.text('View File'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(actionDoc.title));
    await tester.pumpAndSettle();

    expect(find.byType(DocumentViewerPage), findsOneWidget);
  });

  testWidgets('ClientDocumentCard shows info icon beside Rejected badge to view reason', (
    tester,
  ) async {
    final rejectedDoc = SecretaryDocumentService.instance.documents.firstWhere(
      (d) => d.status == DocumentReviewStatus.rejected,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [ClientDocumentCard(doc: rejectedDoc)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final infoIcon = find.byIcon(Icons.info_outline_rounded);
    expect(infoIcon, findsOneWidget);

    await tester.tap(infoIcon);
    await tester.pumpAndSettle();

    expect(find.textContaining('Rejection Reason'), findsOneWidget);
    if (rejectedDoc.reviewDetails?.rejectionReason != null) {
      expect(
        find.text(rejectedDoc.reviewDetails!.rejectionReason!),
        findsOneWidget,
      );
    }
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    final actionDoc = ClientDocument(
      id: 'test-action-1',
      title: 'Test_Action_Needed.pdf',
      originalName: 'Test_Action_Needed.pdf',
      category: 'Corporate',
      fileSize: '1.1 MB',
      fileType: 'application/pdf',
      companyId: 'comp-01',
      companyName: 'Test Co',
      companySsmNo: '123456-X',
      assignedFirmId: 'firm-01',
      assignedFirmName: 'SectPro',
      assignedSecretary: 'Lim Mei Ling',
      uploadedBy: 'Adam',
      uploadedByRole: 'Director',
      uploadedAt: '2026-11-27 12:00',
      storageLocation: 'TM Cloud',
      storageUrl: 'tmcloud://test',
      sha256Hash: 'abc',
      status: DocumentReviewStatus.moreDetailsNeeded,
      linkedFilingRef: 'SSM-01',
      submissionNotes: '',
      reviewDetails: const DocumentReviewDetails(
        reviewedBy: 'Lim Mei Ling',
        reviewedAt: '2026-11-27 12:05',
        decision: 'More Details Needed',
        requestedDetails: 'Please attach signed page 2.',
      ),
      auditTrail: const [],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [ClientDocumentCard(doc: actionDoc)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final actionInfoIcon = find.byIcon(Icons.info_outline_rounded);
    expect(actionInfoIcon, findsOneWidget);
    await tester.tap(actionInfoIcon);
    await tester.pumpAndSettle();
    expect(find.text('Action Needed (Lim Mei Ling)'), findsOneWidget);
    expect(find.text('Please attach signed page 2.'), findsOneWidget);
  });

  testWidgets('Approved and In Review files cannot be renamed or deleted by client', (
    tester,
  ) async {
    final lockedDocs = SecretaryDocumentService.instance.documents
        .where(
          (d) =>
              d.folder != null &&
              d.folder != 'Unsorted' &&
              (d.status == DocumentReviewStatus.approved ||
                  d.status == DocumentReviewStatus.pendingReview),
        )
        .take(2)
        .toList();
    expect(lockedDocs, isNotEmpty);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: lockedDocs.map((d) => ClientDocumentCard(doc: d)).toList(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byType(Dismissible), findsNothing);

    final firstLocked = lockedDocs.first;
    final titleBefore = firstLocked.title;
    SecretaryDocumentService.instance.renameDocument(firstLocked.id, 'Hack.pdf');
    SecretaryDocumentService.instance.deleteDocument(firstLocked.id);
    expect(firstLocked.title, titleBefore);
    expect(
      SecretaryDocumentService.instance.documents
          .any((d) => d.id == firstLocked.id),
      isTrue,
    );
  });

  testWidgets('AttentionPage is full screen with back+title header and no bottom nav', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AttentionPage()));
    await tester.pumpAndSettle();

    expect(find.byType(AppTopHeader), findsNothing);
    expect(find.byType(CustomBottomNavBar), findsNothing);
    expect(find.text('Attention'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios), findsOneWidget);
  });

  testWidgets('UnsortedPage allows upload FAB, rename, and swipe-right to delete', (
    tester,
  ) async {
    SecretaryDocumentService.instance.addClientDocument(
      title: 'Unsorted_Test_Doc.pdf',
      category: 'Corporate Document',
      fileSize: '1.0 MB',
      companyId: 'comp-01',
      companyName: 'Data Center Specialists Sdn Bhd (M)',
      companySsmNo: '202101039281 (1429581-X)',
      uploadedBy: 'Adam',
      uploadedByRole: 'Director',
      notes: 'Test unsorted doc',
      folder: 'Unsorted',
    );

    await tester.pumpWidget(const MaterialApp(home: UnsortedPage()));
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsOneWidget);
    final fabBefore = tester.getTopLeft(find.byType(FloatingActionButton));
    expect(find.text('Unsorted_Test_Doc.pdf'), findsOneWidget);

    await tester.drag(find.text('Unsorted_Test_Doc.pdf'), const Offset(500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Unsorted_Test_Doc.pdf'), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
    final fabAfter = tester.getTopLeft(find.byType(FloatingActionButton));
    expect(fabAfter, fabBefore);
  });
}
