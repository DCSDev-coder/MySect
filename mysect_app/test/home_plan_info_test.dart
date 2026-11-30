import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysect/mobile_app/home/home_page.dart';
import 'package:mysect/mobile_app/more/more_page.dart';

void main() {
  testWidgets('Monthly Secretarial Plan info icon has no Tooltip and opens square popup in landscape', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    final infoIcon = find.byIcon(Icons.info_outline_rounded);
    expect(infoIcon, findsOneWidget);
    expect(find.ancestor(of: infoIcon, matching: find.byType(Tooltip)), findsNothing);

    await tester.tap(infoIcon);
    await tester.pumpAndSettle();

    final dialogSurface = find
        .descendant(
          of: find.byType(Dialog),
          matching: find.byType(Material),
        )
        .first;
    final dialogSize = tester.getSize(dialogSurface);
    expect(dialogSize.width, lessThanOrEqualTo(380));
    expect(dialogSize.height, lessThan(400));
    expect(find.text('Close'), findsOneWidget);

    final titleTopLeft = tester.getTopLeft(
      find.descendant(
        of: dialogSurface,
        matching: find.textContaining('Secretarial'),
      ).first,
    );
    final messageTopLeft = tester.getTopLeft(
      find.descendant(
        of: dialogSurface,
        matching: find.textContaining('monthly'),
      ).first,
    );
    expect(messageTopLeft.dx, closeTo(titleTopLeft.dx, 0.5));
  });

  testWidgets('HomePage centers MySect logo at top and places notification bell beside Good Morning greeting', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    final bellFinder = find.byIcon(Icons.notifications_none);
    final greetingFinder = find.text('Good Morning,');
    final logoFinder = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == 'assets/mysect_logo.png',
    );
    expect(bellFinder, findsOneWidget);
    expect(greetingFinder, findsOneWidget);
    expect(logoFinder, findsOneWidget);
    expect(
      tester.getCenter(logoFinder).dy,
      lessThan(tester.getCenter(greetingFinder).dy),
    );
    expect(
      tester.getCenter(bellFinder).dx,
      greaterThan(tester.getCenter(greetingFinder).dx),
    );
  });

  testWidgets('MorePage Log Out confirmation dialog is compact/square in landscape', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MaterialApp(home: MorePage()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Log out'), 200);
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    final dialogSurface = find
        .descendant(
          of: find.byType(Dialog),
          matching: find.byType(Material),
        )
        .first;
    final dialogSize = tester.getSize(dialogSurface);
    expect(dialogSize.width, lessThanOrEqualTo(360));
    expect(find.text('Yes, Log out'), findsOneWidget);
  });
}
