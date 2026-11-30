import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysect/mobile_app/files/personal_page.dart';
import 'package:mysect/mobile_app/services/secretary_document_service.dart';

void main() {
  testWidgets('PersonalPage displays secretary-configured Director Personal Information slot and attachments', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PersonalPage()));
    await tester.pumpAndSettle();

    expect(find.text('Director Personal Information'), findsOneWidget);

    await tester.tap(find.text('Director Personal Information'));
    await tester.pumpAndSettle();

    expect(find.text('Attachments'), findsOneWidget);
    expect(find.text('Upload Attachment'), findsOneWidget);

    await SecretaryDocumentService.instance.addAttachmentToSlot(
      'slot-pers-01',
      'Director_Address_Proof.pdf',
    );
    await tester.pumpAndSettle();

    expect(find.text('Director_Address_Proof.pdf'), findsOneWidget);
  });
}
