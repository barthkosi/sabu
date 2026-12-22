import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabu/models/catalog.dart';
import 'package:sabu/services/subscription_storage.dart';
import 'package:sabu/theme/app_theme.dart';
import 'package:sabu/widgets/square_crop_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'custom icons persist as relative paths and survive a moved sandbox',
    () async {
      final dir = await Directory.systemTemp.createTemp('sabu-icons');
      addTearDown(() => dir.delete(recursive: true));
      final storage = SubscriptionStorage(dir);
      final source = File('${dir.path}/picked.png');
      await source.writeAsBytes(
        File('assets/services/add_custom.png').readAsBytesSync(),
      );

      final stored = await storage.persistImage(source.path);
      expect(stored, startsWith('custom_icons/'));
      expect(File(storage.resolveIconPath(stored)).existsSync(), isTrue);

      await storage.save(const StoredState(subscriptions: [], history: []));
      final json = jsonDecode(
        await File('${dir.path}/sabu_store.json').readAsString(),
      );
      expect(json, isA<Map>());
      expect(File('${dir.path}/sabu_store.json.tmp').existsSync(), isFalse);

      final legacyAbsolute = storage.resolveIconPath(stored);
      final moved = await Directory.systemTemp.createTemp('sabu-moved');
      addTearDown(() => moved.delete(recursive: true));
      await Directory('${moved.path}/custom_icons').create(recursive: true);
      final name = stored.split('/').last;
      await File(legacyAbsolute).copy('${moved.path}/custom_icons/$name');
      await File(legacyAbsolute).delete();

      final relocated = SubscriptionStorage(moved);
      final recovered = relocated.resolveIconPath(legacyAbsolute);
      expect(File(recovered).existsSync(), isTrue);
      expect(relocated.storedIconPath(legacyAbsolute), stored);
    },
  );

  test('popular and all catalog entries share one image asset', () {
    for (final service in popularServices) {
      expect(service.heroIcon, service.rowIcon);
      final match = allServices.where((item) => item.id == service.id);
      expect(match, hasLength(1));
      expect(match.single.rowIcon, service.rowIcon);
    }
    expect(allServices.any((service) => service.name == 'Nextflix'), isFalse);
    expect(File('assets/services/netflix_popular.jpg').existsSync(), isFalse);
    expect(File('assets/services/prime_popular.jpg').existsSync(), isFalse);
    expect(File('assets/services/figma_popular.png').existsSync(), isFalse);
  });

  testWidgets('square cropper writes a 512 PNG and cancel returns nothing', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('sabu-crop');
    addTearDown(() => dir.deleteSync(recursive: true));
    final source = File('${dir.path}/wide.png');
    source.writeAsBytesSync(
      File('assets/services/add_custom.png').readAsBytesSync(),
    );

    String? result = 'pending';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Builder(
          builder: (context) {
            return TextButton(
              onPressed: () async {
                result = await showSquareCropper(context, source.path);
              },
              child: const Text('Open'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await _pumpCropReady(tester);
    expect(find.text('Crop icon'), findsOneWidget);
    await tester.tap(find.byKey(const Key('crop-cancel')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(result, isNull);

    await tester.tap(find.text('Open'));
    await _pumpCropReady(tester);
    await tester.tap(find.byKey(const Key('crop-use')));
    for (var i = 0; i < 30 && (result == null || result == 'pending'); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
    expect(result, isNotNull);
    expect(result, isNot('pending'));

    await tester.runAsync(() async {
      final bytes = await File(result!).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      expect(frame.image.width, squareCropSize);
      expect(frame.image.height, squareCropSize);
      frame.image.dispose();
    });
  });
}

Future<void> _pumpCropReady(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pump();
    if (find.byKey(const Key('square-crop-viewer')).evaluate().isNotEmpty) {
      return;
    }
  }
  fail('Crop viewer did not appear');
}
