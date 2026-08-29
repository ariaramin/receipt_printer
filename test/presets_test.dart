import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';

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
      final bytes = await File('example/assets/fonts/${entry.value}')
          .readAsBytes();
      await (FontLoader(
        entry.key,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });
  test('nine distinct geometries and non-transactional ticket and coupon', () {
    expect(ReceiptPrinterPreset.all, hasLength(9));
    expect(ReceiptPrinterPreset.all.map((p) => p.id).toSet(), hasLength(9));
    for (final p in ReceiptPrinterPreset.all) {
      expect(ReceiptPrinterPreset.fromJson(p.toJson()), same(p));
    }
    expect(ReceiptPrinterPreset.cinemaTicket.receipt.totals, isEmpty);
    expect(ReceiptPrinterPreset.discountToken.receipt.items, isEmpty);
    expect(
      ReceiptPrinterPreset.cinemaTicket.receipt.code!.type,
      ReceiptCodeType.barcode,
    );
    expect(() => ReceiptCode(data: ''), throwsFormatException);
    expect(
      () => ReceiptCode(data: 'é', type: ReceiptCodeType.barcode),
      throwsFormatException,
    );
  });
  for (final preset in ReceiptPrinterPreset.all) {
    testWidgets('preset golden ${preset.id}', (tester) async {
      debugDisableShadows = false;
      await tester.binding.setSurfaceSize(const Size(500, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'sans-serif'),
          home: Material(
            child: RepaintBoundary(
              key: key,
              child: ColoredBox(
                color: const Color(0xfff0f1ed),
                child: Center(
                  child: ReceiptPrinter(
                    preset: preset,
                    child: ReceiptView(
                      receipt: preset.receipt,
                      formatter: ReceiptFormatter(currency: 'USD'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollable), findsNothing);
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/preset_${preset.id}.png'),
      );
      debugDisableShadows = true;
    }, tags: 'golden');
  }
  testWidgets('preset inheritance and explicit paper overrides', (
    tester,
  ) async {
    const preset = ReceiptPrinterPreset.cinemaTicket;
    Color? paperColor;
    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          child: ReceiptPrinter(
            preset: preset,
            paper: preset.paper.copyWith(
              heightMode: ReceiptPaperHeightMode.fixed,
              height: 600,
            ),
            receiptTheme: preset.theme.copyWith(backgroundColor: Colors.pink),
            interaction: preset.rip.copyWith(enabled: false),
            child: ReceiptPaper(
              child: Builder(
                builder: (context) {
                  paperColor = ReceiptThemeData.of(context).backgroundColor;
                  return const SizedBox(height: 10);
                },
              ),
            ),
          ),
        ),
      ),
    );
    expect(paperColor, Colors.pink);
    expect(tester.getSize(find.byType(ReceiptPaper)).height, 600);
    expect(tester.takeException(), isNull);
  });
}
