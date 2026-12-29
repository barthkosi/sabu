import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabu/models/catalog.dart';
import 'package:sabu/models/subscription.dart';
import 'package:sabu/pages/history_page.dart';
import 'package:sabu/pages/home.dart';
import 'package:sabu/services/subscription_storage.dart';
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

  Widget app(Widget home, {required SubscriptionStore store}) {
    return SubscriptionScope(
      store: store,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: home,
      ),
    );
  }

  Subscription item({
    required String id,
    required double price,
    required DateTime start,
    String cycle = 'Monthly',
  }) {
    return Subscription(
      id: id,
      name: id,
      price: price,
      currencyCode: 'USD',
      cycle: cycle,
      billingDate: start,
      startDate: start,
      iconAsset: netflix.rowIcon,
    );
  }

  test('due totals follow the selected week, month, and year', () {
    final monthly = item(
      id: 'netflix',
      price: 10,
      start: DateTime(2026, 8, 15),
    );
    final weekly = item(
      id: 'gym',
      price: 5,
      start: DateTime(2026, 8, 3),
      cycle: 'Weekly',
    );
    final yearly = item(
      id: 'domain',
      price: 20,
      start: DateTime(2026, 2, 1),
      cycle: 'Yearly',
    );
    final now = DateTime(2026, 8, 5);

    expect(dueCountInPeriod(monthly, now, DuePeriod.week), 0);
    expect(dueCountInPeriod(monthly, now, DuePeriod.month), 1);
    expect(dueCountInPeriod(monthly, now, DuePeriod.year), 5);

    expect(dueCountInPeriod(weekly, now, DuePeriod.week), 1);
    expect(dueCountInPeriod(weekly, now, DuePeriod.month), 5);
    expect(dueCountInPeriod(weekly, now, DuePeriod.year), 22);

    expect(dueCountInPeriod(yearly, now, DuePeriod.week), 0);
    expect(dueCountInPeriod(yearly, now, DuePeriod.month), 0);
    expect(dueCountInPeriod(yearly, now, DuePeriod.year), 1);

    final items = [monthly, weekly, yearly];
    expect(dueTotalForPeriod(items, now, DuePeriod.week), 5);
    expect(dueTotalForPeriod(items, now, DuePeriod.month), 35);
    expect(dueTotalForPeriod(items, now, DuePeriod.year), 180);
    expect(formatDue(items, now: now, period: DuePeriod.month), '\$35.00');
  });

  test('first launch defaults to Due This Month and then persists', () async {
    final dir = await Directory.systemTemp.createTemp('sabu-period');
    addTearDown(() => dir.delete(recursive: true));

    final first = SubscriptionStore();
    await first.attachDisk(SubscriptionStorage(dir));
    expect(first.duePeriod, DuePeriod.month);

    first.setDuePeriod(DuePeriod.week);
    await first.persist();

    final second = SubscriptionStore();
    await second.attachDisk(SubscriptionStorage(dir));
    expect(second.duePeriod, DuePeriod.week);

    second.setDuePeriod(DuePeriod.year);
    await second.persist();

    final third = SubscriptionStore();
    await third.attachDisk(SubscriptionStorage(dir));
    expect(third.duePeriod, DuePeriod.year);
  });

  testWidgets('home defaults to Due This Month and remembers a new period', (
    tester,
  ) async {
    await usePhone(tester);
    final store = SubscriptionStore()
      ..replaceAll([
        item(id: 'netflix', price: 9.99, start: DateTime(2026, 8, 15)),
      ]);
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 8, 5)), store: store),
    );
    await tester.pumpAndSettle();

    expect(find.text('Due This Month'), findsOneWidget);
    expect(find.text('Due This Week'), findsNothing);
    expect(find.text('\$9.99'), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('due-period-button')));
    await tester.pumpAndSettle();
    expect(find.text('Due This Week'), findsOneWidget);
    expect(find.text('Due This Month'), findsWidgets);
    expect(find.text('Due This Year'), findsOneWidget);

    await tester.tap(find.byKey(const Key('period-Due This Week')));
    await tester.pumpAndSettle();
    expect(find.text('Due This Week'), findsOneWidget);
    expect(store.duePeriod, DuePeriod.week);
    expect(find.text('\$0.00'), findsOneWidget);
    expect(find.text('\$9.99'), findsOneWidget);

    await tester.tap(find.byKey(const Key('history-button')));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryPage), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.text('Due This Week'), findsOneWidget);
    expect(store.duePeriod, DuePeriod.week);

    await tester.tap(find.byKey(const Key('due-period-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('period-Due This Year')));
    await tester.pumpAndSettle();
    expect(find.text('Due This Year'), findsOneWidget);
    expect(store.duePeriod, DuePeriod.year);
    expect(find.text('\$49.95'), findsOneWidget);
    expect(find.text('\$9.99'), findsOneWidget);
  });
}
