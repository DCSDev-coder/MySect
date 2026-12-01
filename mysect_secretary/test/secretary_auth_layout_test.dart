import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretary_app/screens/auth/secretary_forgot_password_page.dart';
import 'package:secretary_app/screens/auth/secretary_login_page.dart';

void main() {
  Future<void> pumpAtSize(
    WidgetTester tester,
    Widget page,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(MaterialApp(home: page));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'SecretaryLoginPage matches mysect_app responsive layout on phone and desktop',
    (tester) async {
      await pumpAtSize(tester, const SecretaryLoginPage(), const Size(390, 844));
      final phoneButtonSize = tester.getSize(
        find.widgetWithText(ElevatedButton, 'Login'),
      );
      expect(phoneButtonSize.width, 390 - 48);
      expect(phoneButtonSize.height, 52);
      expect(tester.takeException(), isNull);

      await pumpAtSize(tester, const SecretaryLoginPage(), const Size(1280, 800));
      final desktopButtonSize = tester.getSize(
        find.widgetWithText(ElevatedButton, 'Login'),
      );
      expect(desktopButtonSize.width, lessThanOrEqualTo(480));
      expect(desktopButtonSize.width, greaterThan(342));

      final illustrationFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/login.png',
      );
      expect(illustrationFinder, findsOneWidget);
      final imgCenter = tester.getCenter(illustrationFinder);
      final btnCenter = tester.getCenter(
        find.widgetWithText(ElevatedButton, 'Login'),
      );
      expect(imgCenter.dx, lessThan(btnCenter.dx));
      expect(((imgCenter.dx + btnCenter.dx) / 2 - 640.0).abs(), lessThan(80.0));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'SecretaryForgotPasswordPage matches mysect_app responsive layout',
    (tester) async {
      for (final size in [const Size(390, 844), const Size(1280, 800)]) {
        await pumpAtSize(
          tester,
          const SecretaryForgotPasswordPage(),
          size,
        );
        expect(find.text('Forgot Password?'), findsOneWidget);
        expect(find.text('Send 6-Digit Code'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) => w is RichText && w.text.toPlainText().contains('Back to Login'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    },
  );
}
