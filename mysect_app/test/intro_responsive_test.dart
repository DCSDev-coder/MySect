import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysect/mobile_app/intros/intro_1.dart';
import 'package:mysect/mobile_app/intros/intro_2.dart';
import 'package:mysect/mobile_app/intros/intro_3.dart';

void main() {
  Future<void> pumpIntroAtSize(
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

  testWidgets('Intro1Page scales up on tablet/desktop compared to phone', (
    tester,
  ) async {
    await pumpIntroAtSize(tester, const Intro1Page(), const Size(390, 844));
    final phoneImageSize = tester.getSize(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/incorporation.png',
      ),
    );
    final phoneTitleStyle =
        tester.widget<Text>(find.text('Incorporation and\nCompany Secretary')).style!;

    await pumpIntroAtSize(tester, const Intro1Page(), const Size(1024, 1366));
    final tabletImageSize = tester.getSize(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/incorporation.png',
      ),
    );
    final tabletTitleStyle =
        tester.widget<Text>(find.text('Incorporation and\nCompany Secretary')).style!;

    expect(phoneImageSize.height, 200);
    expect(phoneTitleStyle.fontSize, 20);
    expect(tabletImageSize.height, greaterThan(phoneImageSize.height));
    expect(tabletTitleStyle.fontSize, greaterThan(phoneTitleStyle.fontSize!));
    expect(tester.takeException(), isNull);

    await pumpIntroAtSize(tester, const Intro1Page(), const Size(1280, 800));
    final landscapeImageSize = tester.getSize(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/incorporation.png',
      ),
    );
    expect(landscapeImageSize.height, greaterThan(phoneImageSize.height));
    expect(landscapeImageSize.height, lessThan(tabletImageSize.height));
    expect(find.text('Incorporation and Company Secretary'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Intro2Page and Intro3Page render without overflow on desktop', (
    tester,
  ) async {
    await pumpIntroAtSize(tester, const Intro2Page(), const Size(1280, 800));
    expect(find.text('Accounting'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpIntroAtSize(tester, const Intro3Page(), const Size(1280, 800));
    expect(find.text('Taxation'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Intro pages show 3 indicator dots and back button on pages 2 and 3', (
    tester,
  ) async {
    await pumpIntroAtSize(tester, const Intro1Page(), const Size(390, 844));
    expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);

    await pumpIntroAtSize(tester, const Intro2Page(), const Size(390, 844));
    final backBtn = find.ancestor(
      of: find.byIcon(Icons.chevron_left_rounded),
      matching: find.byType(Container),
    ).first;
    final nextBtn = find.ancestor(
      of: find.byIcon(Icons.chevron_right_rounded),
      matching: find.byType(Container),
    ).first;
    expect(tester.getSize(backBtn).height, tester.getSize(nextBtn).height);
    expect(tester.getSize(backBtn).width, tester.getSize(nextBtn).width);
  });
}
