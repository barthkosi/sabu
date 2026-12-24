import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabu/models/catalog.dart';
import 'package:sabu/pages/home.dart';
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

  SubscriptionStore seeded() {
    return SubscriptionStore()..replaceAll(designedSubscriptions());
  }

  testWidgets('view, edit, confirm, undo, delete, and undo', (tester) async {
    await usePhone(tester);
    final store = seeded();
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 8, 19)), store: store),
    );
    await tester.pumpAndSettle();

    expect(find.text('Subscriptions - 5'), findsOneWidget);
    expect(find.text('Spotify'), findsOneWidget);
    expect(find.text('YouTube Premium'), findsOneWidget);
    expect(find.text('Yearly'), findsOneWidget);
    expect(find.text('\$233.44'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('subscription-2')));
    await tester.pumpAndSettle();
    expect(find.text('Times Paid'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('Total Spent'), findsOneWidget);
    expect(find.text('\$59.94'), findsOneWidget);
    expect(find.text('Free Trial?'), findsOneWidget);
    expect(find.text('No'), findsOneWidget);
    expect(find.text('15 Mar, 2026'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);

    await tester.tap(find.byKey(const Key('details-continue')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price-field')), findsOneWidget);
    expect(find.text('Entertainment'), findsOneWidget);
    expect(find.text('15-03-2026'), findsOneWidget);
    expect(find.text('End Date'), findsNothing);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);

    await tester.enterText(find.byKey(const Key('price-field')), '19.99');
    await tester.tap(find.byKey(const Key('form-continue')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.byKey(const Key('price-field')), findsNothing);
    expect(find.text('Edits saved'), findsOneWidget);
    expect(find.text('\$19.99'), findsOneWidget);
    expect(find.text('\$243.44'), findsOneWidget);
    expect(store.items[2].price, 19.99);
    expect(store.items[2].timesPaid, 6);

    await tester.tap(find.byKey(const Key('undo-button')));
    await tester.pumpAndSettle();
    expect(find.text('Edits saved'), findsNothing);
    expect(find.text('\$233.44'), findsOneWidget);
    expect(store.items[2].price, 9.99);

    await tester.longPress(find.byKey(const ValueKey('subscription-2')));
    await tester.pumpAndSettle();
    expect(find.text('Delete Netflix?'), findsOneWidget);
    expect(find.byKey(const Key('sheet-handle')), findsNothing);
    expect(
      find.text(
        'This removes the subscription from your list. You can undo it right after.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('delete-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Delete Netflix?'), findsNothing);

    await tester.longPress(find.byKey(const ValueKey('subscription-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('Subscription deleted'), findsOneWidget);
    expect(find.text('Subscriptions - 4'), findsOneWidget);
    expect(find.text('Netflix'), findsNothing);
    expect(find.text('\$223.45'), findsOneWidget);

    await tester.tap(find.byKey(const Key('undo-button')));
    await tester.pumpAndSettle();
    expect(find.text('Netflix'), findsOneWidget);
    expect(find.text('Subscriptions - 5'), findsOneWidget);
    expect(find.text('Subscription deleted'), findsNothing);
  });

  testWidgets('edit and delete toasts dismiss on their own', (tester) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(const HomePage(initialToast: 'Edits saved'), store: seeded()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('Edits saved'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Edits saved'), findsNothing);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('outside tap slides the details sheet down', (tester) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 8, 19)), store: seeded()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('subscription-2')));
    await tester.pumpAndSettle();
    final openTop = tester.getTopLeft(find.text('Times Paid')).dy;

    await tester.tapAt(const Offset(200, 80));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Times Paid'), findsOneWidget);
    final midTop = tester.getTopLeft(find.text('Times Paid')).dy;
    expect(midTop, greaterThan(openTop));

    await tester.pumpAndSettle();
    expect(find.text('Times Paid'), findsNothing);
  });

  testWidgets('edit swaps details content without replaying the sheet', (
    tester,
  ) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 8, 19)), store: seeded()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('subscription-2')));
    await tester.pumpAndSettle();
    final openTop = tester.getTopLeft(find.byKey(const Key('sheet-handle'))).dy;

    await tester.tap(find.byKey(const Key('details-continue')));
    await tester.pump();
    expect(find.byKey(const Key('price-field')), findsOneWidget);
    final editTop = tester.getTopLeft(find.byKey(const Key('sheet-handle'))).dy;
    expect((editTop - openTop).abs(), lessThan(80));
    expect(editTop, lessThan(500));
    await tester.pumpAndSettle();
    expect(find.text('Times Paid'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price-field')), findsOneWidget);
    final settledTop = tester
        .getTopLeft(find.byKey(const Key('sheet-handle')))
        .dy;
    expect((settledTop - openTop).abs(), lessThan(80));
    expect(settledTop, lessThan(500));
  });

  testWidgets('buttons shrink and darken while pressed', (tester) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 8, 19)), store: seeded()),
    );
    await tester.pumpAndSettle();

    final fab = find.byKey(const Key('add-fab'));
    final gesture = await tester.startGesture(tester.getCenter(fab));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    final pressed = tester.widget<AnimatedScale>(
      find.descendant(of: fab, matching: find.byType(AnimatedScale)),
    );
    expect(pressed.scale, 0.92);
    expect(
      find.descendant(of: fab, matching: find.byType(DecoratedBox)),
      findsWidgets,
    );

    await gesture.cancel();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    final released = tester.widget<AnimatedScale>(
      find.descendant(of: fab, matching: find.byType(AnimatedScale)),
    );
    expect(released.scale, 1);
  });

  testWidgets('due dates dim while the finger is down', (tester) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 8, 19)), store: seeded()),
    );
    await tester.pumpAndSettle();

    final sort = find.byKey(const Key('sort-button'));
    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: sort, matching: find.byType(Opacity)),
          )
          .opacity,
      1,
    );

    final gesture = await tester.startGesture(tester.getCenter(sort));
    await tester.pump();
    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: sort, matching: find.byType(Opacity)),
          )
          .opacity,
      0.6,
    );
    expect(
      find.descendant(of: sort, matching: find.byType(AnimatedScale)),
      findsNothing,
    );

    await gesture.up();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: sort, matching: find.byType(Opacity)),
          )
          .opacity,
      0.6,
    );
  });

  testWidgets('holding a subscription card shrinks it', (tester) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(HomePage(now: () => DateTime(2026, 8, 19)), store: seeded()),
    );
    await tester.pumpAndSettle();

    final card = find.byKey(const ValueKey('subscription-2'));
    final gesture = await tester.startGesture(tester.getCenter(card));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    final pressed = tester.widget<AnimatedScale>(
      find.descendant(of: card, matching: find.byType(AnimatedScale)),
    );
    expect(pressed.scale, 0.92);
    expect(find.text('Delete Netflix?'), findsNothing);

    await tester.pump(kLongPressTimeout);
    await tester.pumpAndSettle();
    expect(find.text('Delete Netflix?'), findsOneWidget);
    final held = tester.widget<AnimatedScale>(
      find.descendant(of: card, matching: find.byType(AnimatedScale)),
    );
    expect(held.scale, 0.92);

    await gesture.up();
    await tester.pumpAndSettle();
    final released = tester.widget<AnimatedScale>(
      find.descendant(of: card, matching: find.byType(AnimatedScale)),
    );
    expect(released.scale, 1);
  });

  testWidgets('undo toast enters from the top', (tester) async {
    await usePhone(tester);
    await tester.pumpWidget(
      app(const HomePage(initialToast: 'Edits saved'), store: seeded()),
    );
    final start = tester.getTopLeft(find.text('Edits saved')).dy;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    final end = tester.getTopLeft(find.text('Edits saved')).dy;
    expect(start, lessThan(end));
    expect(end, greaterThan(84));
  });
}
