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

  test(
    'added, edited, and deleted subscriptions survive a disk reload',
    () async {
      final dir = await Directory.systemTemp.createTemp('sabu-persist');
      addTearDown(() => dir.delete(recursive: true));
      final image = File('${dir.path}/picked.png');
      await image.writeAsBytes(List<int>.filled(16, 7));

      final first = SubscriptionStore();
      await first.attachDisk(SubscriptionStorage(dir));
      expect(first.items, hasLength(5));
      expect(File('${dir.path}/sabu_store.json').existsSync(), isTrue);

      first.add(
        Subscription(
          name: 'Custom Cam',
          price: 4.5,
          currencyCode: 'USD',
          cycle: 'Monthly',
          billingDate: DateTime(2026, 8, 20),
          iconAsset: addCustom.rowIcon,
          iconFile: image.path,
          iconFit: BoxFit.cover,
        ),
      );
      await first.persist();
      final added = first.items.last;
      expect(added.iconFile, isNot(image.path));
      expect(File(added.iconFile!).existsSync(), isTrue);

      final edited = List<Subscription>.of(first.items);
      edited[2] = edited[2].copyWith(price: 19.99);
      first.replaceAll(edited);
      await first.persist();

      first.replaceAll([
        for (final item in first.items)
          if (item.name != 'Chowdeck') item,
      ]);
      await first.persist();

      final second = SubscriptionStore();
      await second.attachDisk(SubscriptionStorage(dir));
      expect(second.items.map((item) => item.name), [
        'Spotify',
        'Duolingo',
        'Netflix',
        'YouTube Premium',
        'Custom Cam',
      ]);
      expect(second.items[2].price, 19.99);
      expect(second.items.last.iconFile, isNotNull);
      expect(File(second.items.last.iconFile!).existsSync(), isTrue);
      expect(second.history.any((entry) => entry.name == 'Chowdeck'), isTrue);
      expect(second.subscriptionById('chowdeck'), isNull);
    },
  );

  test(
    'saved empty data is not replaced by the designed sample list',
    () async {
      final dir = await Directory.systemTemp.createTemp('sabu-empty');
      addTearDown(() => dir.delete(recursive: true));
      final storage = SubscriptionStorage(dir);
      await storage.save(const StoredState(subscriptions: [], history: []));

      final store = SubscriptionStore();
      await store.attachDisk(storage);
      expect(store.items, isEmpty);
      expect(store.history, isEmpty);
    },
  );

  testWidgets('sort menu reorders the home list', (tester) async {
    await usePhone(tester);
    final store = SubscriptionStore()..replaceAll(designedSubscriptions());
    await tester.pumpWidget(app(const HomePage(), store: store));
    await tester.pumpAndSettle();

    expect(find.text('Sort'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sort-button')));
    await tester.pumpAndSettle();
    expect(find.text('Due Date'), findsOneWidget);
    expect(find.text('Alphabetical'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sort-Alphabetical')));
    await tester.pumpAndSettle();
    expect(find.text('Alphabetical'), findsOneWidget);
    expect(find.text('Sort'), findsNothing);

    final names = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .whereType<String>()
        .where(
          (value) => const {
            'Chowdeck',
            'Duolingo',
            'Netflix',
            'Spotify',
            'YouTube Premium',
          }.contains(value),
        )
        .toList();
    expect(names, [
      'Chowdeck',
      'Duolingo',
      'Netflix',
      'Spotify',
      'YouTube Premium',
    ]);

    await tester.tap(find.byKey(const Key('sort-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sort-Due Date')));
    await tester.pumpAndSettle();
    expect(find.text('Due Date'), findsOneWidget);
    final dueNames = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .whereType<String>()
        .where(
          (value) => const {
            'Chowdeck',
            'Duolingo',
            'Netflix',
            'Spotify',
            'YouTube Premium',
          }.contains(value),
        )
        .toList();
    expect(dueNames.first, 'YouTube Premium');
    expect(dueNames.last, 'Spotify');

    await tester.tap(find.byKey(const Key('sort-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sort-Price')));
    await tester.pumpAndSettle();
    expect(find.text('Price'), findsWidgets);
    final priceNames = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .whereType<String>()
        .where(
          (value) => const {
            'Chowdeck',
            'Duolingo',
            'Netflix',
            'Spotify',
            'YouTube Premium',
          }.contains(value),
        )
        .toList();
    expect(priceNames.first, 'Chowdeck');
    expect(priceNames.last, 'YouTube Premium');
  });

  testWidgets('history lists payments and hides actions for deleted subs', (
    tester,
  ) async {
    await usePhone(tester);
    final store = SubscriptionStore()
      ..replaceAll(designedSubscriptions(), nextHistory: designedHistory());
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 8, 19)), store: store),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('history-button')));
    await tester.pumpAndSettle();
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('19 Aug, 2026'), findsOneWidget);
    expect(find.text('15 Aug, 2026'), findsWidgets);
    expect(find.text('9 Aug, 2026'), findsWidgets);
    expect(find.text('2 Aug, 2026'), findsWidgets);

    await tester.tap(find.byKey(const Key('history-history-netflix')));
    await tester.pumpAndSettle();
    expect(find.text('Date'), findsOneWidget);
    expect(find.text('Start Date'), findsOneWidget);
    expect(find.text('15 Mar, 2026'), findsOneWidget);
    expect(find.text('Times Paid'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('\$59.94'), findsOneWidget);
    expect(find.byKey(const Key('history-delete')), findsOneWidget);
    expect(find.byKey(const Key('history-edit')), findsOneWidget);

    await tester.tapAt(const Offset(200, 80));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history-back')));
    await tester.pumpAndSettle();

    store.replaceAll([
      for (final item in store.items)
        if (item.id != 'netflix') item,
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history-history-netflix')));
    await tester.pumpAndSettle();
    expect(find.text('Netflix'), findsWidgets);
    expect(find.byKey(const Key('history-delete')), findsNothing);
    expect(find.byKey(const Key('history-edit')), findsNothing);
  });

  testWidgets('history details sheet can be opened directly', (tester) async {
    await usePhone(tester);
    final store = SubscriptionStore()
      ..replaceAll(designedSubscriptions(), nextHistory: designedHistory());
    await tester.pumpWidget(
      app(
        HistoryPage(
          now: () => DateTime(2026, 8, 19),
          openEntryId: 'history-netflix',
        ),
        store: store,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Free Trial?'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
  });
}
