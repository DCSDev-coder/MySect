import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysect/mobile_app/files/add_file_menu.dart';

void main() {
  testWidgets('showAddMenu prompts client for a document title on upload', (
    tester,
  ) async {
    String? uploadedTitle;
    String? uploadedSource;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => showAddMenu(
                  context,
                  onFilePicked: (fileName, sourceLabel) {
                    uploadedTitle = fileName;
                    uploadedSource = sourceLabel;
                  },
                ),
                child: const Text('Open Menu'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Menu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();

    expect(find.text('Document Title'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Signed Board Resolution');
    await tester.tap(find.text('Upload'));
    await tester.pumpAndSettle();

    expect(uploadedTitle, 'Signed Board Resolution');
    expect(uploadedSource, 'Scanned Document');
  });

  testWidgets('promptForFileTitle does not overflow when keyboard opens in landscape', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => promptForFileTitle(context, 'sample.pdf'),
                child: const Text('Prompt'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Prompt'));
    await tester.pumpAndSettle();

    expect(find.text('Document Title'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
