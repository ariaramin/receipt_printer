import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';
import 'package:receipt_printer/src/rendering/paper_contour.dart';

void main() {
  test('all contours are deterministic and bounded for narrow/tall paper', () {
    for (final shape in ReceiptPaperEdgeShape.values) {
      for (final size in [const Size(3, 2), const Size(300, 40000)]) {
        final edge = ReceiptPaperEdge(shape: shape, depth: 12, seed: 29);
        final contour = PaperContour(edge, edge, BorderRadius.zero);
        final path = contour.getClip(size);
        expect(identical(path, contour.getClip(size)), isTrue);
        expect(path.getBounds().left, greaterThanOrEqualTo(0));
        expect(path.getBounds().right, lessThanOrEqualTo(size.width));
        expect(path.getBounds().top, greaterThanOrEqualTo(0));
        expect(path.getBounds().bottom, lessThanOrEqualTo(size.height));
        expect(path.contains(Offset(size.width / 2, size.height / 2)), isTrue);
      }
    }
    for (final preset in ReceiptPrinterPreset.all) {
      expect(ReceiptPrinterPreset.fromJson(preset.toJson()), same(preset));
    }
    expect(
      () => ReceiptPrinterPreset.fromJson({'version': 2, 'id': 'pos80'}),
      throwsFormatException,
    );
  });

  testWidgets('content and fixed target expand without internal scrolling', (
    tester,
  ) async {
    final content = ValueNotifier<double>(180);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          child: Center(
            child: ValueListenableBuilder<double>(
              valueListenable: content,
              builder: (_, height, _) => SizedBox(
                width: 200,
                child: ReceiptPaper(
                  key: key,
                  paperStyle: const ReceiptPaperStyle(
                    heightMode: ReceiptPaperHeightMode.fixed,
                    height: 400,
                  ),
                  theme: const ReceiptThemeData(
                    contentPadding: EdgeInsets.zero,
                  ),
                  child: SizedBox(height: height),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(key)).height, 400);
    content.value = 1500;
    await tester.pump();
    expect(tester.getSize(find.byKey(key)).height, 1500);
    expect(
      find.descendant(of: find.byKey(key), matching: find.byType(Scrollable)),
      findsNothing,
    );
    expect(
      find.descendant(of: find.byKey(key), matching: find.byType(Scrollbar)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    content.dispose();
  });

  testWidgets(
    'capture exports full height and separates receipt from printer',
    (tester) async {
      final controller = ReceiptPrinterController();
      await expectLater(controller.captureReceipt(), throwsStateError);
      await tester.pumpWidget(
        MaterialApp(
          home: SingleChildScrollView(
            child: Center(
              child: ReceiptPrinter(
                controller: controller,
                style: const ReceiptPrinterStyle(
                  width: 280,
                  outputWidthFactor: 1,
                  outputInset: 0,
                ),
                child: const ReceiptPaper(
                  theme: ReceiptThemeData(contentPadding: EdgeInsets.zero),
                  paperStyle: ReceiptPaperStyle(
                    shadow: ReceiptPaperShadowStyle(enabled: false),
                  ),
                  child: SizedBox(height: 2200, width: 280),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(controller.isAttached, isTrue);
      Future<ui.Image> decode(Future<Uint8List> source) async {
        final bytes = await source;
        final codec = await ui.instantiateImageCodec(bytes);
        try {
          return (await codec.getNextFrame()).image;
        } finally {
          codec.dispose();
        }
      }

      final image = await tester.runAsync(
        () => decode(
          controller.captureReceipt(
            options: const ReceiptCaptureOptions(pixelRatio: 2),
          ),
        ),
      );
      expect(image!.width, 560);
      expect(image.height, 4400);
      image.dispose();
      final printer = await tester.runAsync(
        () => decode(
          controller.capturePrinterPreview(
            options: const ReceiptCaptureOptions(
              pixelRatio: 1,
              padding: 12,
              backgroundColor: Colors.white,
            ),
          ),
        ),
      );
      expect(printer!.width, 304);
      expect(printer.height, greaterThan(2224));
      printer.dispose();
      await expectLater(
        controller.captureReceipt(
          options: const ReceiptCaptureOptions(pixelRatio: 10),
        ),
        throwsArgumentError,
      );
      await expectLater(
        controller.captureReceipt(
          options: const ReceiptCaptureOptions(pixelRatio: double.nan),
        ),
        throwsArgumentError,
      );
      await tester.pumpWidget(const SizedBox());
      expect(controller.isAttached, isFalse);
      await expectLater(controller.captureReceipt(), throwsStateError);
      controller.dispose();
    },
  );
}
