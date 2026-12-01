import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysect/mobile_app/authentication/forgot_password_page.dart';
import 'package:mysect/mobile_app/authentication/login_page.dart';
import 'package:mysect/mobile_app/authentication/signup_page.dart';
import 'package:mysect/mobile_app/authentication/verification_page.dart';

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

  testWidgets('LoginPage constrains form width on desktop and keeps phone full width', (
    tester,
  ) async {
    await pumpAtSize(tester, const LoginPage(), const Size(390, 844));
    final phoneButtonSize = tester.getSize(find.widgetWithText(ElevatedButton, 'Login'));
    expect(phoneButtonSize.width, 390 - 48);
    expect(tester.takeException(), isNull);

    await pumpAtSize(tester, const LoginPage(), const Size(1280, 800));
    final desktopButtonSize = tester.getSize(find.widgetWithText(ElevatedButton, 'Login'));
    expect(desktopButtonSize.width, lessThanOrEqualTo(520));
    expect(desktopButtonSize.width, greaterThan(342));
    expect(tester.takeException(), isNull);
  });

  testWidgets('SignupPage, ForgotPasswordPage, and VerificationPage render cleanly on tablet and desktop', (
    tester,
  ) async {
    for (final size in [const Size(768, 1024), const Size(1280, 800)]) {
      await pumpAtSize(tester, const SignupPage(), size);
      expect(find.text('Sign Up'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await pumpAtSize(tester, const ForgotPasswordPage(), size);
      expect(find.text('Send 6-Digit Code'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await pumpAtSize(
        tester,
        const VerificationPage(email: 'user@example.com'),
        size,
      );
      expect(find.text('Enter verification code'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('LoginPage keeps focus and accepts typing when keyboard opens in tablet landscape', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
    });

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.pumpAndSettle();

    final emailField = find.byType(TextField).first;
    await tester.tap(emailField);
    await tester.pump();

    // Simulate soft keyboard opening in tablet landscape (shrinks Scaffold height below 550dp)
    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();

    await tester.enterText(emailField, 'hello@mysect.com');
    await tester.pump();

    expect(find.text('hello@mysect.com'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('LoginPage centers side-by-side layout in landscape and stacks in portrait', (
    tester,
  ) async {
    final illustrationFinder = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == 'assets/login.png',
    );
    final buttonFinder = find.widgetWithText(ElevatedButton, 'Login');

    await pumpAtSize(tester, const LoginPage(), const Size(1400, 800));
    final landscapeImgCenter = tester.getCenter(illustrationFinder);
    final landscapeBtnCenter = tester.getCenter(buttonFinder);
    expect(landscapeImgCenter.dx, lessThan(landscapeBtnCenter.dx));
    final pairMidX = (landscapeImgCenter.dx + landscapeBtnCenter.dx) / 2;
    expect((pairMidX - 700.0).abs(), lessThan(80.0));

    await pumpAtSize(tester, const LoginPage(), const Size(768, 1024));
    final portraitImgCenter = tester.getCenter(illustrationFinder);
    final portraitBtnCenter = tester.getCenter(buttonFinder);
    expect(portraitImgCenter.dy, lessThan(portraitBtnCenter.dy));
  });
}
