import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';

void main() {
  testWidgets('PNG export captures a painted surface and enforces a budget', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: RepaintBoundary(
            key: key,
            child: ReceiptView(receipt: Receipt(title: 'PNG test')),
          ),
        ),
      ),
    );
    final png = await tester.runAsync(
      () => ReceiptRenderer.capturePng(key, pixelRatio: 1),
    );
    expect(png!.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
    await expectLater(
      ReceiptRenderer.capturePng(key, maxPixels: 1),
      throwsArgumentError,
    );
    await expectLater(
      ReceiptRenderer.capturePng(key, pixelRatio: double.nan),
      throwsArgumentError,
    );
    await expectLater(
      ReceiptRenderer.capturePng(GlobalKey()),
      throwsStateError,
    );
  });
}
