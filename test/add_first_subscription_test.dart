import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabu/models/catalog.dart';
import 'package:sabu/models/subscription.dart';
import 'package:sabu/pages/home.dart';
import 'package:sabu/pages/splash_page.dart';
import 'package:sabu/state/subscription_scope.dart';
import 'package:sabu/theme/app_theme.dart';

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

  testWidgets('splash replaces itself with the empty home', (tester) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(const SplashPage(duration: Duration(milliseconds: 20))),
    );
    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.byType(HomePage), findsOneWidget);
    final homeTop = tester.getTopLeft(find.text('Sabu')).dx;
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byType(HomePage), findsOneWidget);
    expect(tester.getTopLeft(find.text('Sabu')).dx, homeTop);
    await tester.pumpAndSettle();
    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.text('No Subscriptions'), findsOneWidget);
    expect(find.text('\$0.00'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Sabu')).dx, homeTop);
  });

  testWidgets('adding Netflix from the sheet returns it on the home list', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(app(const HomePage()));
    await tester.pumpAndSettle();

    expect(find.text('Due This Month'), findsOneWidget);
    expect(find.text('Subscriptions'), findsOneWidget);
    expect(find.text('Due Date'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-fab')));
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Popular'), findsOneWidget);
    final sheet = find.byKey(const Key('add-sheet'));
    final sheetTop = tester.getTopLeft(sheet).dy;
    final sheetLeft = tester.getTopLeft(sheet).dx;
    final searchBar = find.byKey(const Key('service-search-bar'));
    final searchTop = tester.getTopLeft(searchBar).dy;
    final searchLeft = tester.getTopLeft(searchBar).dx;
    final grabber = find.byKey(const Key('add-sheet-grabber'));
    expect(grabber, findsOneWidget);
    expect(searchLeft - sheetLeft, searchTop - sheetTop);
    expect(tester.getSize(grabber), const Size(36, 5));
    expect(
      tester.getTopLeft(grabber).dy - sheetTop,
      searchTop - tester.getBottomLeft(grabber).dy,
    );
    expect(tester.getCenter(grabber).dx, tester.getCenter(sheet).dx);
    expect(find.text('Netflix'), findsOneWidget);
    expect(find.text('Nextflix'), findsNothing);
    expect(find.text('Amazon Prime Video'), findsOneWidget);
    expect(find.text('X'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('popular-netflix')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add-sheet')), findsOneWidget);
    expect(find.byKey(const Key('sheet-handle')), findsNothing);
    expect(find.text('Popular'), findsNothing);
    expect(find.text('Netflix'), findsOneWidget);
    expect(find.text('Free Trial?'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);
    expect(find.text('USD'), findsOneWidget);
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('End Date'), findsNothing);

    await tester.enterText(find.byKey(const Key('price-field')), '9.99');
    await tester.tap(find.byKey(const Key('category-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entertainment').last);
    await tester.pumpAndSettle();
    expect(find.text('Entertainment'), findsOneWidget);

    await tester.tap(find.byKey(const Key('trial-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('End Date'), findsOneWidget);
    expect(find.byKey(const Key('trial-start-field')), findsOneWidget);
    expect(find.byKey(const Key('start-date-field')), findsNothing);
    expect(find.text('Monthly'), findsOneWidget);

    await tester.tap(find.byKey(const Key('reminder-add')));
    await tester.pumpAndSettle();
    expect(find.text('1 day before'), findsOneWidget);

    await tester.tap(find.byKey(const Key('reminder-remove')));
    await tester.pumpAndSettle();
    expect(find.text('1 day before'), findsNothing);

    await tester.tap(find.byKey(const Key('reminder-add')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('form-back')));
    await tester.pumpAndSettle();
    expect(find.text('Popular'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('popular-netflix')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('price-field')), '9.99');
    await tester.tap(find.byKey(const Key('start-date-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('form-continue')));
    await tester.pumpAndSettle();

    expect(find.text('Subscriptions - 1'), findsOneWidget);
    expect(find.text('Netflix'), findsOneWidget);
    expect(find.text('\$9.99'), findsNWidgets(2));
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('No Subscriptions'), findsNothing);
  });

  testWidgets('search expands the sheet and filters only the all list', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(app(const HomePage(openAddSheet: true)));
    await tester.pumpAndSettle();

    final netflixTile = tester.getSize(
      find.byKey(const ValueKey('popular-netflix')),
    );
    final primeTile = tester.getSize(
      find.byKey(const ValueKey('popular-prime')),
    );
    expect(netflixTile.width, moreOrLessEquals(primeTile.width, epsilon: 0.5));
    expect(netflixTile.width, lessThan(120));

    await tester.tap(find.byKey(const Key('service-search')));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const Key('add-sheet'))).dy,
      lessThan(120),
    );
    expect(find.text('Popular'), findsOneWidget);
    final expandedNetflix = tester.getSize(
      find.byKey(const ValueKey('popular-netflix')),
    );
    final expandedX = tester.getSize(find.byKey(const ValueKey('popular-x')));
    expect(
      expandedNetflix.width,
      moreOrLessEquals(expandedX.width, epsilon: 0.5),
    );
    expect(expandedNetflix.width, greaterThan(60));
    expect(expandedNetflix.width, lessThan(120));

    await tester.enterText(
      find.byKey(const Key('service-search')),
      'Amazon Prime',
    );
    await tester.pumpAndSettle();
    expect(find.text('Popular'), findsNothing);
    expect(find.byKey(const ValueKey('popular-prime')), findsNothing);
    expect(find.text('Amazon Prime Video'), findsOneWidget);
    expect(find.text('Add Custom'), findsOneWidget);
    expect(find.text('ChatGPT'), findsNothing);
    expect(find.byKey(const ValueKey('service-netflix')), findsNothing);

    await tester.enterText(find.byKey(const Key('service-search')), 'Netflix');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('service-netflix')), findsOneWidget);
    expect(find.byKey(const ValueKey('service-nextflix')), findsNothing);
    expect(find.text('Add Custom'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('service-search')),
      'no-such-service',
    );
    await tester.pumpAndSettle();
    expect(find.text('Add Custom'), findsOneWidget);
    expect(find.byKey(const ValueKey('service-netflix')), findsNothing);

    await tester.enterText(find.byKey(const Key('service-search')), 'x');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('service-x')), findsOneWidget);
    expect(find.text('Add Custom'), findsOneWidget);
    expect(find.text('Popular'), findsNothing);
  });

  testWidgets('picking a service swaps the add sheet and fits the form', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(const HomePage(openAddSheet: true, expandAddSheet: true)),
    );
    await tester.pumpAndSettle();

    final expandedTop = tester
        .getTopLeft(find.byKey(const Key('add-sheet')))
        .dy;
    final expandedHeight = tester
        .getSize(find.byKey(const Key('add-sheet')))
        .height;
    expect(expandedTop, lessThan(120));

    await tester.tap(find.byKey(const ValueKey('popular-netflix')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('add-sheet')), findsOneWidget);
    expect(find.byKey(const Key('sheet-handle')), findsNothing);
    expect(find.text('Popular'), findsNothing);
    expect(find.text('Free Trial?'), findsOneWidget);
    expect(find.byKey(const Key('add-sheet-handle')), findsOneWidget);
    final formSheetTop = tester
        .getTopLeft(find.byKey(const Key('add-sheet')))
        .dy;
    final formGrabber = find.byKey(const Key('add-sheet-grabber'));
    expect(tester.getTopLeft(formGrabber).dy - formSheetTop, 3.5);
    expect(
      tester.getTopLeft(find.byKey(const Key('custom-icon'))).dy - formSheetTop,
      20,
    );

    final formTop = tester.getTopLeft(find.byKey(const Key('add-sheet'))).dy;
    final formHeight = tester
        .getSize(find.byKey(const Key('add-sheet')))
        .height;
    expect(formTop, greaterThan(expandedTop + 40));
    expect(formHeight, lessThan(expandedHeight - 40));

    await tester.tap(find.byKey(const Key('form-back')));
    await tester.pumpAndSettle();
    expect(find.text('Popular'), findsOneWidget);
    expect(find.byKey(const Key('add-sheet')), findsOneWidget);
  });

  testWidgets('add custom opens the form and the icon opens the gallery', (
    tester,
  ) async {
    await usePhone(tester);
    var calls = 0;
    await tester.pumpWidget(
      app(
        HomePage(
          openAddSheet: true,
          pickImage: (context) async {
            calls += 1;
            return null;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('service-add-custom')));
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(find.text('Add Custom'), findsOneWidget);
    expect(find.byKey(const Key('custom-plus')), findsOneWidget);
    expect(find.text('Free Trial?'), findsOneWidget);
    expect(find.text('Popular'), findsNothing);

    await tester.tap(find.byKey(const Key('custom-icon')));
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.text('Free Trial?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('custom-icon')));
    await tester.pumpAndSettle();
    expect(calls, 2);

    await tester.tap(find.byKey(const Key('custom-name')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('custom-name-field')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('custom-name-field')),
      'Studio Pass',
    );
    await tester.pump();
    expect(find.text('Studio Pass'), findsOneWidget);
  });

  testWidgets('add custom uses the search text as the name', (tester) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(const HomePage(openAddSheet: true, expandAddSheet: true)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('service-search')), 'Grokbots');
    await tester.pumpAndSettle();
    expect(find.text('Add Custom'), findsOneWidget);
    expect(find.byKey(const ValueKey('service-netflix')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('service-add-custom')));
    await tester.pumpAndSettle();
    expect(find.text('Grokbots'), findsOneWidget);
    expect(find.text('Add Custom'), findsNothing);
    expect(find.byKey(const Key('custom-plus')), findsOneWidget);
    expect(find.text('Free Trial?'), findsOneWidget);
  });

  testWidgets('a stored subscription is listed with its billing date', (
    tester,
  ) async {
    await usePhone(tester);
    final store = SubscriptionStore()
      ..add(
        Subscription(
          name: 'Netflix',
          price: 9.99,
          currencyCode: 'USD',
          cycle: 'Monthly',
          billingDate: DateTime(2026, 8, 15),
          iconAsset: netflix.rowIcon,
        ),
      );
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 8, 1)), store: store),
    );
    await tester.pumpAndSettle();
    expect(find.text('\$9.99'), findsNWidgets(2));
    expect(find.text('15 Aug, 2026'), findsOneWidget);
    expect(find.text('Subscriptions - 1'), findsOneWidget);
  });
}
