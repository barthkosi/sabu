import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabu/models/catalog.dart';
import 'package:sabu/pages/home.dart';
import 'package:sabu/state/subscription_scope.dart';
import 'package:sabu/theme/app_theme.dart';
import 'package:sabu/widgets/sheet_motion.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> usePhone(WidgetTester tester) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    const padding = FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    tester.view.padding = padding;
    tester.view.viewPadding = padding;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
  }

  Widget app(Widget home, {SubscriptionStore? store}) {
    return SubscriptionScope(
      store: store ?? SubscriptionStore(),
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: home,
      ),
    );
  }

  SubscriptionStore seeded() {
    return SubscriptionStore()..replaceAll(designedSubscriptions());
  }

  Finder sheetScrollable(Finder sheet) {
    return find.descendant(
      of: sheet,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );
  }

  ScrollPosition sheetScroll(WidgetTester tester, Finder sheet) {
    return tester.state<ScrollableState>(sheetScrollable(sheet)).position;
  }

  Future<void> dragBody(
    WidgetTester tester,
    Finder target,
    Offset offset,
  ) async {
    await tester.drag(target, offset);
    await tester.pump();
  }

  testWidgets('add search to form scales and fades the sheet content', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(const HomePage(openAddSheet: true, expandAddSheet: true)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('popular-netflix')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    final switcher = find.byKey(const Key('sheet-content-switcher'));
    expect(switcher, findsOneWidget);
    expect(find.text('Popular'), findsOneWidget);
    expect(find.byKey(const Key('price-field')), findsOneWidget);

    final fades = tester
        .widgetList<FadeTransition>(
          find.descendant(of: switcher, matching: find.byType(FadeTransition)),
        )
        .toList();
    final scales = tester
        .widgetList<ScaleTransition>(
          find.descendant(of: switcher, matching: find.byType(ScaleTransition)),
        )
        .toList();
    expect(fades, isNotEmpty);
    expect(scales, isNotEmpty);
    expect(
      fades.any((fade) => fade.opacity.value > 0 && fade.opacity.value < 1),
      isTrue,
    );
    expect(
      scales.any(
        (scale) =>
            scale.scale.value > sheetSwapScale && scale.scale.value < 1,
      ),
      isTrue,
    );

    await tester.pumpAndSettle();
    expect(find.text('Popular'), findsNothing);
    expect(find.byKey(const Key('price-field')), findsOneWidget);
  });

  testWidgets('details to edit scales and fades the sheet content', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 8, 19)), store: seeded()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('subscription-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('details-continue')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    final switcher = find.byKey(const Key('sheet-content-switcher'));
    expect(switcher, findsOneWidget);
    expect(find.text('Times Paid'), findsOneWidget);
    expect(find.byKey(const Key('price-field')), findsOneWidget);

    final fades = tester.widgetList<FadeTransition>(
      find.descendant(of: switcher, matching: find.byType(FadeTransition)),
    );
    final scales = tester.widgetList<ScaleTransition>(
      find.descendant(of: switcher, matching: find.byType(ScaleTransition)),
    );
    expect(
      fades.any((fade) => fade.opacity.value > 0 && fade.opacity.value < 1),
      isTrue,
    );
    expect(
      scales.any(
        (scale) =>
            scale.scale.value > sheetSwapScale && scale.scale.value < 1,
      ),
      isTrue,
    );

    await tester.pumpAndSettle();
    expect(find.text('Times Paid'), findsNothing);
    expect(find.byKey(const Key('price-field')), findsOneWidget);

    await tester.tap(find.byKey(const Key('form-back')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Times Paid'), findsOneWidget);
    expect(find.byKey(const Key('price-field')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price-field')), findsNothing);
    expect(find.text('Times Paid'), findsOneWidget);
  });

  testWidgets('reduced motion skips the sheet content swap animation', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: app(const HomePage(openAddSheet: true, expandAddSheet: true)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('popular-netflix')));
    await tester.pump();
    expect(find.text('Popular'), findsNothing);
    expect(find.byKey(const Key('price-field')), findsOneWidget);
  });

  testWidgets('dragging the add search body at the top dismisses the sheet', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(const HomePage(openAddSheet: true, expandAddSheet: true)),
    );
    await tester.pumpAndSettle();
    expect(sheetScroll(tester, find.byKey(const Key('add-sheet'))).pixels, 0);

    await dragBody(
      tester,
      find.byKey(const ValueKey('service-netflix')),
      const Offset(0, 180),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add-sheet')), findsNothing);
    expect(find.text('Popular'), findsNothing);
  });

  testWidgets(
    'dragging the add search list while scrolled does not dismiss the sheet',
    (tester) async {
      await usePhone(tester);
      await tester.pumpWidget(
        app(const HomePage(openAddSheet: true, expandAddSheet: true)),
      );
      await tester.pumpAndSettle();

      final sheet = find.byKey(const Key('add-sheet'));
      await tester.drag(sheetScrollable(sheet), const Offset(0, -280));
      await tester.pumpAndSettle();
      final scrolled = sheetScroll(tester, sheet).pixels;
      expect(scrolled, greaterThan(0));

      await dragBody(tester, sheetScrollable(sheet), const Offset(0, 80));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('add-sheet')), findsOneWidget);
      expect(find.byKey(const Key('add-sheet-handle')), findsOneWidget);
      expect(sheetScroll(tester, sheet).pixels, lessThan(scrolled));
      expect(sheetScroll(tester, sheet).pixels, greaterThan(0));

      sheetScroll(tester, sheet).jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('add-sheet')), findsOneWidget);
      expect(sheetScroll(tester, sheet).pixels, 0);

      await dragBody(
        tester,
        sheetScrollable(sheet),
        const Offset(0, 180),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('add-sheet')), findsNothing);
    },
  );

  testWidgets('dragging the add form body dismisses back to search', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(const HomePage(openAddSheet: true, expandAddSheet: true)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('popular-netflix')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price-field')), findsOneWidget);

    await dragBody(
      tester,
      find.byKey(const Key('price-field')),
      const Offset(0, 180),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price-field')), findsNothing);
    expect(find.text('Popular'), findsOneWidget);
    expect(find.byKey(const Key('add-sheet')), findsOneWidget);
  });

  testWidgets('dragging the details body at the top dismisses the sheet', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 8, 19)), store: seeded()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('subscription-2')));
    await tester.pumpAndSettle();
    expect(find.text('Times Paid'), findsOneWidget);

    await dragBody(tester, find.text('Times Paid'), const Offset(0, 180));
    await tester.pumpAndSettle();
    expect(find.text('Times Paid'), findsNothing);
    expect(find.byKey(const Key('sheet-handle')), findsNothing);
  });

  testWidgets('dragging the edit body returns to details', (tester) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 8, 19)), store: seeded()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('subscription-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('details-continue')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price-field')), findsOneWidget);

    await dragBody(
      tester,
      find.byKey(const Key('price-field')),
      const Offset(0, 180),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price-field')), findsNothing);
    expect(find.text('Times Paid'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('sheet-handle'))).dy,
      lessThan(500),
    );
  });

  testWidgets('tapping search and a service still works after body drag setup', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(const HomePage(openAddSheet: true, expandAddSheet: true)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('service-search')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('service-search')), 'Netflix');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('service-netflix')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('service-netflix')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price-field')), findsOneWidget);

    await tester.tap(find.byKey(const Key('price-field')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('price-field')), '12.99');
    expect(find.text('12.99'), findsOneWidget);
  });
}
