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
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pumpAndSettle();
    expect(find.text('No Subscriptions'), findsOneWidget);
    expect(find.text('\$0.00'), findsOneWidget);
  });

  testWidgets('adding Netflix from the sheet returns it on the home list', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(app(const HomePage()));
    await tester.pumpAndSettle();

    expect(find.text('Due This Week'), findsOneWidget);
    expect(find.text('Subscriptions'), findsOneWidget);
    expect(find.text('Sort'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-fab')));
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Popular'), findsOneWidget);
    expect(find.text('Netflix'), findsNothing);
    expect(find.text('Nextflix'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('popular-netflix')));
    await tester.pumpAndSettle();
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

  testWidgets('search filters the service list', (tester) async {
    await usePhone(tester);
    await tester.pumpWidget(app(const HomePage(openAddSheet: true)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('service-search')), 'claude');
    await tester.pumpAndSettle();
    expect(find.text('Claude'), findsOneWidget);
    expect(find.text('Nextflix'), findsNothing);
    expect(find.text('Popular'), findsNothing);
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
    await tester.pumpWidget(app(const HomePage(), store: store));
    await tester.pumpAndSettle();
    expect(find.text('\$9.99'), findsNWidgets(2));
    expect(find.text('15 Aug, 2026'), findsOneWidget);
    expect(find.text('Subscriptions - 1'), findsOneWidget);
  });
}
