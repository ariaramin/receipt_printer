import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';

void main() {
  testWidgets('standalone paper propagates local tokens to custom children', (
    tester,
  ) async {
    ReceiptThemeData? observed;
    await tester.pumpWidget(
      MaterialApp(
        home: ReceiptPaper(
          theme: const ReceiptThemeData(dividerColor: Colors.pink),
          child: Builder(
            builder: (context) {
              observed = ReceiptThemeData.of(context);
              return const SizedBox(height: 10);
            },
          ),
        ),
      ),
    );
    expect(observed!.dividerColor, Colors.pink);
  });
  test('theme interpolation preserves all tokens at endpoints', () {
    const a = ReceiptThemeData();
    final b = a.copyWith(
      width: 440,
      toothDepth: 0,
      teeth: 12,
      paperShape: ReceiptPaperShape.ticket,
      topShade: true,
      itemSpacing: 20,
      sectionSpacing: 30,
      dividerThickness: 2,
      contentPadding: const EdgeInsets.all(30),
      borderRadius: BorderRadius.circular(8),
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      dividerColor: Colors.green,
      dividerStyle: ReceiptDividerStyle.dotted,
      bodyStyle: const TextStyle(fontSize: 16),
      titleStyle: const TextStyle(fontSize: 24),
      totalStyle: const TextStyle(fontSize: 32),
      footerStyle: const TextStyle(fontSize: 14),
      border: Border.all(),
      shadows: [const BoxShadow(blurRadius: 8)],
      headerAlignment: TextAlign.start,
      footerAlignment: TextAlign.end,
      amountTextDirection: TextDirection.ltr,
    );
    expect(a.lerp(b, 0).width, 320);
    expect(a.lerp(b, 1).width, 440);
    expect(a.lerp(b, .5).width, 380);
    expect(a.lerp(b, 1).backgroundColor, Colors.black);
    expect(a.lerp(b, 1).dividerStyle, ReceiptDividerStyle.dotted);
    expect(a.lerp(b, 1).topShade, isTrue);
    expect(a.lerp(b, 0).paperShape, ReceiptPaperShape.serrated);
    expect(a.lerp(b, 1).paperShape, ReceiptPaperShape.ticket);
    expect(b.copyWith(clearAmountDirection: true).amountTextDirection, isNull);
    expect(a.lerp(null, .5), same(a));
  });
}
