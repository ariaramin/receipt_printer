import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';
import 'package:receipt_printer_example/gallery/gallery_app.dart';
import 'package:receipt_printer_example/gallery/gallery_controller.dart';
import 'package:receipt_printer_example/gallery/gallery_fields.dart';
import 'package:receipt_printer_example/gallery/gallery_page.dart';
import 'package:receipt_printer_example/gallery/gallery_theme.dart';
import 'package:receipt_printer_example/gallery/widgets/gallery_presets.dart';

void main() {
  setUpAll(() async {
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    for (final entry in {
      'sans-serif': 'Vazirmatn-Regular.ttf',
      'monospace': 'RobotoMono.ttf',
      'packages/receipt_printer/ReceiptMono': 'RobotoMono.ttf',
      'packages/receipt_printer/ReceiptSans': 'Vazirmatn-Regular.ttf',
    }.entries) {
      final bytes = await File('assets/fonts/${entry.value}').readAsBytes();
      await (FontLoader(
        entry.key,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });
  test('preset selection, valid overrides, reset and minimal API', () {
    final c = GalleryController();
    addTearDown(c.dispose);
    for (final preset in ReceiptPrinterPreset.all) {
      c.select(preset);
      final original = c.api;
      expect(c.config.paper, preset.paper);
      expect(c.config.rip.physics.maxPull, preset.rip.physics.maxPull);
      expect(c.config.rip.paperColor, preset.rip.paperColor);
      expect(original, contains('preset: ReceiptPrinterPreset.${preset.id}'));
      expect(original, isNot(contains('copyWith')));
      c.edit('machineColor', '123456');
      expect(c.config.shell.machineColor, const Color(0xff123456));
      expect(c.api, contains('0xFF123456'));
      c.edit('machineColor', colorHex(preset.shell.machineColor));
      expect(c.api, original);
      c.title('Changed');
      expect(c.api, contains('Changed'));
      c.reset();
      expect(c.api, original);
    }
  });
  test('item edits preserve caller-owned tax, discount and totals', () {
    final controller = GalleryController();
    addTearDown(controller.dispose);
    expect(GalleryController.validateAmount('-50', signed: true), isNull);
    expect(GalleryController.validateAmount('-50'), isNotNull);
    final totals = [
      ReceiptTotal(label: 'Tax', amount: 80),
      ReceiptTotal(label: 'Discount', amount: -50),
      ReceiptTotal(label: 'Total', amount: 1030, emphasized: true),
    ];
    controller.receipt(
      Receipt(
        items: [ReceiptItem(title: 'Coffee', unitPrice: 1000)],
        totals: totals,
      ),
    );
    controller.itemField(0, 'price', 2000);
    expect(controller.config.receipt.subtotal, 2000);
    expect(controller.config.receipt.totals, totals);
    controller.item(0, null);
    expect(controller.config.receipt.subtotal, 0);
    expect(controller.config.receipt.totals, totals);
  });
  for (final size in [const Size(1440, 1000), const Size(390, 844)]) {
    testWidgets('Gallery responsive ${size.width}', (tester) async {
      debugDisableShadows = false;
      addTearDown(() => debugDisableShadows = true);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final controller = GalleryController();
      addTearDown(controller.dispose);
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: GalleryTheme.light,
          home: RepaintBoundary(
            key: key,
            child: GalleryPage(controller: controller),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(key),
        matchesGoldenFile(
          'goldens/gallery_${size.width > 1000 ? 'desktop' : 'mobile'}.png',
        ),
      );
      debugDisableShadows = true;
      String? clipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.tap(find.text('Copy API'));
      await tester.pumpAndSettle();
      expect(clipboard, controller.api);
      expect(find.text('Copied'), findsWidgets);
      await tester.pumpWidget(const SizedBox());
    }, tags: 'golden');
  }
  testWidgets('switch, edit, API and keyboard preset browsing', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final controller = GalleryController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: GalleryTheme.light,
        home: GalleryPage(controller: controller),
      ),
    );
    await tester.ensureVisible(find.text('Cinema Ticket'));
    await tester.tap(find.text('Cinema Ticket'));
    await tester.pumpAndSettle();
    expect(controller.config.preset, ReceiptPrinterPreset.cinemaTicket);
    expect(find.text('ADMIT ONE'), findsWidgets);
    await tester.tap(find.text('Receipt', skipOffstage: false).first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'INTERSTELLAR'),
      'YOUR FILM',
    );
    await tester.pumpAndSettle();
    expect(controller.api, contains('YOUR FILM'));
    expect(tester.takeException(), isNull);
    final presetList = find.descendant(
      of: find.byType(GalleryPresets),
      matching: find.byType(ListView),
    );
    await tester.drag(presetList, const Offset(600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modern Minimal'));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(controller.config.preset, ReceiptPrinterPreset.posCounter);
  });
  testWidgets('Gallery alias route', (tester) async {
    await tester.pumpWidget(const GalleryApp(initialLocation: '/gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Copy API'), findsOneWidget);
    expect(find.text('Receipt Studio'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('mobile interaction tab and large-text layout remain usable', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = GalleryController();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: GalleryTheme.light,
        home: GalleryPage(controller: c),
      ),
    );
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(8, 300), const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Interaction').first);
    await tester.tap(find.text('Interaction').first);
    await tester.pumpAndSettle();
    expect(c.group, 'Interaction');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      MaterialApp(
        theme: GalleryTheme.light,
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: GalleryPage(controller: c),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
