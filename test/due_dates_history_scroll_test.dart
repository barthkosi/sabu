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
import 'package:sabu/widgets/sheet_chrome.dart';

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

  Subscription monthly({
    required DateTime start,
    String cycle = 'Monthly',
    bool freeTrial = false,
    DateTime? trialEnd,
  }) {
    return Subscription(
      id: 'netflix',
      name: 'Netflix',
      price: 9.99,
      currencyCode: 'USD',
      cycle: cycle,
      billingDate: start,
      startDate: start,
      iconAsset: netflix.rowIcon,
      freeTrial: freeTrial,
      trialEnd: trialEnd,
    );
  }

  test('next due date advances by cycle and stays on today', () {
    final item = monthly(start: DateTime(2025, 12, 20));
    expect(nextDueDate(item, DateTime(2026, 1, 10)), DateTime(2026, 1, 20));
    expect(nextDueDate(item, DateTime(2026, 1, 20)), DateTime(2026, 1, 20));
    expect(nextDueDate(item, DateTime(2026, 1, 21)), DateTime(2026, 2, 20));
    expect(
      nextDueDate(monthly(start: DateTime(2026, 1, 31)), DateTime(2026, 2, 1)),
      DateTime(2026, 2, 28),
    );
    expect(
      nextDueDate(
        monthly(start: DateTime(2026, 1, 1), cycle: 'Weekly'),
        DateTime(2026, 1, 10),
      ),
      DateTime(2026, 1, 15),
    );
    expect(
      nextDueDate(
        monthly(start: DateTime(2025, 3, 4), cycle: 'Yearly'),
        DateTime(2026, 3, 5),
      ),
      DateTime(2027, 3, 4),
    );
    expect(
      nextDueDate(
        monthly(
          start: DateTime(2026, 1, 1),
          freeTrial: true,
          trialEnd: DateTime(2026, 2, 1),
        ),
        DateTime(2026, 1, 20),
      ),
      DateTime(2026, 2, 1),
    );
  });

  test('passed due dates become history once and survive a reload', () async {
    final dir = await Directory.systemTemp.createTemp('sabu-history');
    addTearDown(() => dir.delete(recursive: true));
    final store = SubscriptionStore();
    await store.attachDisk(SubscriptionStorage(dir));
    store.add(monthly(start: DateTime(2025, 12, 20)));
    store.syncPayments(DateTime(2026, 1, 21));
    expect(store.history, hasLength(2));
    expect(
      store.history.map((entry) => entry.date).toSet(),
      {DateTime(2025, 12, 20), DateTime(2026, 1, 20)},
    );
    expect(store.items.single.timesPaid, 2);
    store.syncPayments(DateTime(2026, 1, 21));
    expect(store.history, hasLength(2));
    await store.persist();

    final reloaded = SubscriptionStore();
    await reloaded.attachDisk(SubscriptionStorage(dir));
    reloaded.syncPayments(DateTime(2026, 1, 21));
    await reloaded.persist();
    expect(reloaded.history, hasLength(2));
    expect(reloaded.items.single.startDate, DateTime(2025, 12, 20));
    expect(reloaded.items.single.timesPaid, 2);
  });

  testWidgets('clean disk start shows an empty home', (tester) async {
    await usePhone(tester);
    late Directory dir;
    late SubscriptionStore store;
    await tester.runAsync(() async {
      dir = await Directory.systemTemp.createTemp('sabu-clean-home');
      store = SubscriptionStore();
      await store.attachDisk(SubscriptionStorage(dir));
    });
    addTearDown(() => dir.delete(recursive: true));
    await tester.pumpWidget(app(const HomePage(), store: store));
    await tester.pumpAndSettle();
    expect(find.text('No Subscriptions'), findsOneWidget);
    expect(find.text('Spotify'), findsNothing);
    expect(find.text('Netflix'), findsNothing);
  });

  testWidgets('home list shows the next due date and keeps the start date', (
    tester,
  ) async {
    await usePhone(tester);
    final store = SubscriptionStore()
      ..replaceAll([monthly(start: DateTime(2025, 12, 20))]);
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 1, 10)), store: store),
    );
    await tester.pumpAndSettle();
    expect(find.text('20 Jan, 2026'), findsOneWidget);
    expect(find.text('20 Dec, 2025'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('subscription-0')));
    await tester.pumpAndSettle();
    expect(find.text('Start Date'), findsOneWidget);
    expect(find.text('20 Dec, 2025'), findsOneWidget);
  });

  testWidgets('history lists one row per passed due date', (tester) async {
    await usePhone(tester);
    final store = SubscriptionStore()
      ..replaceAll([monthly(start: DateTime(2025, 12, 20))]);
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 1, 21)), store: store),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history-button')));
    await tester.pumpAndSettle();
    expect(find.text('20 Dec, 2025'), findsWidgets);
    expect(find.text('20 Jan, 2026'), findsWidgets);
    expect(find.byKey(const Key('history-pay-netflix-2025-12-20')), findsOneWidget);
    expect(find.byKey(const Key('history-pay-netflix-2026-1-20')), findsOneWidget);
  });

  testWidgets('scrolling the add sheet does not shrink a service row', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(
        const HomePage(openAddSheet: true, expandAddSheet: true),
        store: SubscriptionStore(),
      ),
    );
    await tester.pumpAndSettle();

    final row = find.byKey(const ValueKey('service-netflix'));
    final gesture = await tester.startGesture(tester.getCenter(row));
    await tester.pump();
    await gesture.moveBy(const Offset(0, -80));
    await tester.pump();
    expect(
      tester
          .widget<AnimatedScale>(
            find.descendant(of: row, matching: find.byType(AnimatedScale)),
          )
          .scale,
      1,
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Free Trial?'), findsNothing);

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('Free Trial?'), findsOneWidget);
  });

  testWidgets('pressing an add-sheet row still shrinks it', (tester) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(
        const HomePage(openAddSheet: true, expandAddSheet: true),
        store: SubscriptionStore(),
      ),
    );
    await tester.pumpAndSettle();
    final row = find.byKey(const ValueKey('service-netflix'));
    final gesture = await tester.startGesture(tester.getCenter(row));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    expect(
      tester
          .widget<AnimatedScale>(
            find.descendant(of: row, matching: find.byType(AnimatedScale)),
          )
          .scale,
      0.92,
    );
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('scrolling history does not shrink a payment row', (tester) async {
    await usePhone(tester);
    final store = SubscriptionStore()
      ..replaceAll([monthly(start: DateTime(2025, 1, 20))]);
    store.syncPayments(DateTime(2026, 1, 21));
    await tester.pumpWidget(
      app(HistoryPage(now: () => DateTime(2026, 1, 21)), store: store),
    );
    await tester.pumpAndSettle();

    final row = find.byType(ServiceRow).first;
    final gesture = await tester.startGesture(tester.getCenter(row));
    await tester.pump();
    await gesture.moveBy(const Offset(0, -80));
    await tester.pump();
    expect(
      tester
          .widget<AnimatedScale>(
            find.descendant(of: row, matching: find.byType(AnimatedScale)),
          )
          .scale,
      1,
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Times Paid'), findsNothing);

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('Times Paid'), findsOneWidget);
  });
}
