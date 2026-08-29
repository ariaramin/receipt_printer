import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';

Widget captureHost(ReceiptPrinterController controller) => MaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(
      child: Center(
        child: ReceiptPrinter(
          controller: controller,
          interaction: const ReceiptRipConfig(enabled: true, tearOffset: 16),
          confetti: const ReceiptConfettiConfig(
            enabled: true,
            trigger: ReceiptConfettiTrigger.manual,
          ),
          child: const ReceiptPaper(
            child: SizedBox(height: 200, child: Text('Keep this receipt')),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'captures omit confetti and hints; detached paper has a real torn contour',
    (tester) async {
      final controller = ReceiptPrinterController();
      await tester.pumpWidget(captureHost(controller));
      await tester.pumpAndSettle();
      Future<Uint8List> paper() async => (await tester.runAsync(
        () => controller.captureReceipt(
          options: const ReceiptCaptureOptions(pixelRatio: 1),
        ),
      ))!;
      Future<Uint8List> printer() async {
        final pending = controller.capturePrinterPreview(
          options: const ReceiptCaptureOptions(pixelRatio: 1),
        );
        await tester.pump();
        return (await tester.runAsync(() => pending))!;
      }

      final original = await paper();
      final printerBefore = await printer();
      await tester.pump();
      final burst = controller.triggerConfetti();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
      expect(await paper(), orderedEquals(original));
      expect(await printer(), orderedEquals(printerBefore));
      await tester.pumpAndSettle();
      await burst;
      final gesture = await tester.startGesture(
        tester.getCenter(find.bySemanticsLabel('Tear receipt')),
      );
      await gesture.moveBy(const Offset(0, 35));
      await tester.pump();
      expect(await paper(), orderedEquals(original));
      final rejected = expectLater(
        controller.capturePrinterPreview(),
        throwsStateError,
      );
      await tester.pump();
      await rejected;
      await gesture.moveBy(const Offset(0, 100));
      await gesture.up();
      await tester.pumpAndSettle();
      final detached = await paper();
      expect(detached, isNot(orderedEquals(original)));
      expect(await printer(), isNot(orderedEquals(printerBefore)));
      await tester.pump();
      final reset = controller.resetReceipt();
      await tester.pumpAndSettle();
      await reset;
      expect(await paper(), orderedEquals(original));
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );

  testWidgets(
    'interaction goldens cover attached, pulling, detached and burst',
    (tester) async {
      final controller = ReceiptPrinterController();
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(key: key, child: captureHost(controller)),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/interaction_attached.png'),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.bySemanticsLabel('Tear receipt')),
      );
      await gesture.moveBy(const Offset(10, 40));
      await tester.pump();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/interaction_pulling.png'),
      );
      await gesture.moveBy(const Offset(10, 100));
      await gesture.up();
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/interaction_detached.png'),
      );
      final burst = controller.triggerConfetti();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/interaction_confetti.png'),
      );
      await tester.pumpAndSettle();
      await burst;
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
    tags: 'golden',
  );
}
