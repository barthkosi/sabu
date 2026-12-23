import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabu/models/catalog.dart';
import 'package:sabu/models/subscription.dart';
import 'package:sabu/pages/home.dart';
import 'package:sabu/services/subscription_storage.dart';
import 'package:sabu/state/subscription_scope.dart';
import 'package:sabu/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final phase = Platform.environment['SABU_PERSIST_PHASE'];
  final dirPath = Platform.environment['SABU_PERSIST_DIR'];

  test('cold start phase writes or reloads disk state', () async {
    if (phase == null || dirPath == null) {
      return;
    }
    final dir = Directory(dirPath);
    await dir.create(recursive: true);
    final storage = SubscriptionStorage(dir);

    if (phase == 'write') {
      final image = File('${dir.path}/picked.png');
      await image.writeAsBytes(
        File('assets/services/add_custom.png').readAsBytesSync(),
      );
      final store = SubscriptionStore();
      await store.attachDisk(storage);
      store.replaceAll(designedSubscriptions());
      store.add(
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
      await store.persist();
      final edited = List<Subscription>.of(store.items);
      final netflix = edited.indexWhere((item) => item.id == 'netflix');
      edited[netflix] = edited[netflix].copyWith(price: 19.99);
      store.replaceAll(edited);
      await store.persist();
      store.replaceAll([
        for (final item in store.items)
          if (item.id != 'chowdeck') item,
      ]);
      await store.persist();
      return;
    }

    final store = SubscriptionStore();
    await store.attachDisk(storage);
    expect(store.items.map((item) => item.name), [
      'Spotify',
      'Duolingo',
      'Netflix',
      'YouTube Premium',
      'Custom Cam',
    ]);
    expect(store.items[2].price, 19.99);
    expect(store.subscriptionById('chowdeck'), isNull);
    expect(store.items.last.iconFile, startsWith('custom_icons/'));
    expect(
      File(storage.resolveIconPath(store.items.last.iconFile!)).existsSync(),
      isTrue,
    );
    expect(store.history.any((entry) => entry.name == 'Chowdeck'), isTrue);
  }, skip: phase == null || dirPath == null);

  testWidgets('reload from disk keeps the mutated home list', (tester) async {
    if (phase != 'shot' || dirPath == null) {
      return;
    }
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    const padding = FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    tester.view.padding = padding;
    tester.view.viewPadding = padding;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);

    final sans = FontLoader('GoogleSans')
      ..addFont(rootBundle.load('assets/fonts/GoogleSansFlex_24pt-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/GoogleSansFlex_24pt-Medium.ttf'));
    await tester.runAsync(sans.load);
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/InterVariable.ttf'));
    await tester.runAsync(inter.load);

    final store = SubscriptionStore();
    await tester.runAsync(
      () => store.attachDisk(SubscriptionStorage(Directory(dirPath))),
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: SubscriptionScope(
          store: store,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light,
            home: const HomePage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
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
      final name = Platform.environment['SABU_PERSIST_SHOT'] ?? 'persist-shot';
      final file = File('/tmp/sabu-shots/$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes!.buffer.asUint8List());
    });
    expect(find.text('Custom Cam'), findsOneWidget);
    expect(find.text('Chowdeck'), findsNothing);
    expect(find.text('\$19.99'), findsOneWidget);
  }, skip: phase != 'shot' || dirPath == null);
}
