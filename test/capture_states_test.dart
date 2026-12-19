import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabu/models/catalog.dart';
import 'package:sabu/models/subscription.dart';
import 'package:sabu/pages/history_page.dart';
import 'package:sabu/pages/home.dart';
import 'package:sabu/pages/splash_page.dart';
import 'package:sabu/state/subscription_scope.dart';
import 'package:sabu/theme/app_theme.dart';
import 'package:sabu/widgets/subscription_form_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const outDir = '/tmp/sabu-shots';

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

  Widget frame(Widget home, {SubscriptionStore? store}) {
    return RepaintBoundary(
      key: const Key('shot'),
      child: SubscriptionScope(
        store: store ?? SubscriptionStore(),
        child: MaterialApp(
          key: home.key,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          home: home,
        ),
      ),
    );
  }

  Future<void> shoot(
    WidgetTester tester,
    String name, {
    bool settle = true,
  }) async {
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('shot')),
      );
      final image = await boundary.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('$outDir/$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes!.buffer.asUint8List());
    });
  }

  Future<void> loadFonts() async {
    final sans = FontLoader('GoogleSans')
      ..addFont(rootBundle.load('assets/fonts/GoogleSansFlex_24pt-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/GoogleSansFlex_24pt-Medium.ttf'));
    await sans.load();
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/InterVariable.ttf'));
    await inter.load();
  }

  testWidgets('capture designed states', (tester) async {
    await usePhone(tester);
    await tester.runAsync(loadFonts);

    await tester.pumpWidget(
      frame(const SplashPage(key: Key('splash'), duration: Duration(days: 1))),
    );
    await tester.pump();
    await shoot(tester, 'splash');

    await tester.pumpWidget(frame(const HomePage(key: Key('empty'))));
    await shoot(tester, 'empty-home');

    await tester.pumpWidget(
      frame(const HomePage(key: Key('collapsed'), openAddSheet: true)),
    );
    await shoot(tester, 'add-collapsed');

    await tester.pumpWidget(
      frame(
        const HomePage(
          key: Key('expanded'),
          openAddSheet: true,
          expandAddSheet: true,
        ),
      ),
    );
    await shoot(tester, 'add-expanded');

    await tester.pumpWidget(
      frame(HomePage(key: const Key('form-empty'), openService: netflix)),
    );
    await shoot(tester, 'form-empty');

    await tester.pumpWidget(
      frame(
        HomePage(
          key: const Key('form-filled'),
          openService: netflix,
          seed: FormSeed(
            price: '9.99',
            category: 'Entertainment',
            startDate: DateTime(2026, 9, 15),
          ),
        ),
      ),
    );
    await shoot(tester, 'form-filled');

    await tester.pumpWidget(
      frame(
        HomePage(
          key: const Key('form-trial'),
          openService: netflix,
          seed: FormSeed(
            price: '',
            startDate: DateTime(2026, 9, 24),
            freeTrial: true,
            trialStart: DateTime(2026, 9, 24),
            trialEnd: DateTime(2026, 10, 24),
            reminder: true,
          ),
        ),
      ),
    );
    await shoot(tester, 'form-trial');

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
      frame(const HomePage(key: Key('home-one')), store: store),
    );
    await shoot(tester, 'home-one');

    await tester.pumpWidget(
      frame(const HomePage(key: Key('search-focus'), openAddSheet: true)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('service-search')));
    await tester.pumpAndSettle();
    await shoot(tester, 'search-focused');

    await tester.enterText(
      find.byKey(const Key('service-search')),
      'Amazon Prime',
    );
    await tester.pumpAndSettle();
    await shoot(tester, 'search-prime');

    await tester.pumpWidget(
      frame(HomePage(key: const Key('dropdown'), openService: netflix)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('category-field')));
    await tester.pumpAndSettle();
    await shoot(tester, 'dropdown-category');
    await tester.tapAt(const Offset(360, 200));
    await tester.pumpAndSettle();

    final five = SubscriptionStore()..replaceAll(designedSubscriptions());
    await tester.pumpWidget(
      frame(const HomePage(key: Key('home-five')), store: five),
    );
    await shoot(tester, 'home-five');

    final detailItems = designedSubscriptions();
    detailItems[2] = Subscription(
      name: netflix.name,
      price: 9.99,
      currencyCode: 'USD',
      cycle: 'Monthly',
      billingDate: DateTime(2026, 3, 15),
      iconAsset: netflix.rowIcon,
      category: 'Entertainment',
      timesPaid: 6,
    );
    await tester.pumpWidget(
      frame(
        const HomePage(key: Key('details'), viewIndex: 2),
        store: SubscriptionStore()..replaceAll(detailItems),
      ),
    );
    await shoot(tester, 'details');

    final editItems = designedSubscriptions();
    editItems[2] = Subscription(
      name: netflix.name,
      price: 9.99,
      currencyCode: 'USD',
      cycle: 'Monthly',
      billingDate: DateTime(2026, 9, 15),
      iconAsset: netflix.rowIcon,
      category: 'Entertainment',
      timesPaid: 6,
    );
    await tester.pumpWidget(
      frame(
        const HomePage(key: Key('edit'), viewIndex: 2, editOpen: true),
        store: SubscriptionStore()..replaceAll(editItems),
      ),
    );
    await shoot(tester, 'edit');

    final confirmItems = designedSubscriptions();
    await tester.pumpWidget(
      frame(
        HomePage(
          key: const Key('confirm'),
          viewIndex: 2,
          confirmOpen: true,
          confirmDraft: Subscription(
            name: netflix.name,
            price: 19.99,
            currencyCode: 'USD',
            cycle: 'Monthly',
            billingDate: confirmItems[2].billingDate,
            iconAsset: netflix.rowIcon,
            category: 'Entertainment',
            timesPaid: 6,
          ),
        ),
        store: SubscriptionStore()..replaceAll(confirmItems),
      ),
    );
    await shoot(tester, 'confirm');

    final savedItems = designedSubscriptions();
    savedItems[2] = Subscription(
      name: netflix.name,
      price: 19.99,
      currencyCode: 'USD',
      cycle: 'Monthly',
      billingDate: DateTime(2026, 8, 15),
      iconAsset: netflix.rowIcon,
      category: 'Entertainment',
      timesPaid: 6,
    );
    await tester.pumpWidget(
      frame(
        const HomePage(key: Key('edits-saved'), initialToast: 'Edits saved'),
        store: SubscriptionStore()..replaceAll(savedItems),
      ),
    );
    await shoot(tester, 'edits-saved', settle: false);

    final deletedItems = designedSubscriptions()..removeAt(2);
    await tester.pumpWidget(
      frame(
        const HomePage(
          key: Key('deleted'),
          initialToast: 'Subscription deleted',
        ),
        store: SubscriptionStore()..replaceAll(deletedItems),
      ),
    );
    await shoot(tester, 'deleted', settle: false);

    await tester.pumpWidget(
      frame(
        const HomePage(key: Key('delete'), deleteIndex: 2),
        store: SubscriptionStore()..replaceAll(designedSubscriptions()),
      ),
    );
    await shoot(tester, 'delete');

    await tester.pumpWidget(
      frame(
        const HomePage(key: Key('sort-home')),
        store: SubscriptionStore()..replaceAll(designedSubscriptions()),
      ),
    );
    await shoot(tester, 'sort-home');

    await tester.pumpWidget(
      frame(
        const HomePage(key: Key('sort-menu'), sortMenuOpen: true),
        store: SubscriptionStore()..replaceAll(designedSubscriptions()),
      ),
    );
    await shoot(tester, 'sort-menu');

    await tester.pumpWidget(
      frame(
        const HomePage(
          key: Key('sort-alpha'),
          initialSort: SubscriptionSort.alphabetical,
        ),
        store: SubscriptionStore()..replaceAll(designedSubscriptions()),
      ),
    );
    await shoot(tester, 'sort-alpha');

    DateTime frozenNow() => DateTime(2026, 8, 19);

    await tester.pumpWidget(
      frame(
        HomePage(key: const Key('history-home'), now: frozenNow),
        store: SubscriptionStore()
          ..replaceAll(designedSubscriptions(), nextHistory: designedHistory()),
      ),
    );
    await shoot(tester, 'history-home');

    await tester.pumpWidget(
      frame(
        HistoryPage(key: const Key('history-list'), now: frozenNow),
        store: SubscriptionStore()
          ..replaceAll(designedSubscriptions(), nextHistory: designedHistory()),
      ),
    );
    await shoot(tester, 'history-list');

    await tester.pumpWidget(
      frame(
        HistoryPage(
          key: const Key('history-details'),
          now: frozenNow,
          openEntryId: 'pay-netflix-2026-8-15',
        ),
        store: SubscriptionStore()
          ..replaceAll(designedSubscriptions(), nextHistory: designedHistory()),
      ),
    );
    await shoot(tester, 'history-details');

    await tester.pumpWidget(
      frame(
        HistoryPage(
          key: const Key('history-edit'),
          now: frozenNow,
          openEntryId: 'pay-netflix-2026-8-15',
          editOpen: true,
        ),
        store: SubscriptionStore()
          ..replaceAll(designedSubscriptions(), nextHistory: designedHistory()),
      ),
    );
    await shoot(tester, 'history-edit');

    final inactive = designedSubscriptions()
      ..removeWhere((item) => item.id == 'netflix');
    await tester.pumpWidget(
      frame(
        HistoryPage(
          key: const Key('history-details-inactive'),
          now: frozenNow,
          openEntryId: 'history-netflix',
        ),
        store: SubscriptionStore()
          ..replaceAll(inactive, nextHistory: designedHistory()),
      ),
    );
    await shoot(tester, 'history-details-inactive');
  });
}
