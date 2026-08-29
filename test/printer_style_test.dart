import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';

void main() {
  testWidgets(
    'all shells support narrow RTL, large text, lazy output and slots',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final receipt = Receipt(
        items: List.generate(
          1000,
          (i) => ReceiptItem(
            title:
                '\u06a9\u0627\u0644\u0627\u06cc \u0646\u0645\u0648\u0646\u0647 $i',
            unitPrice: 100,
          ),
        ),
      );
      for (final style in const [
        ReceiptPrinterStyle(),
        ReceiptPrinterStyle.compact(),
        ReceiptPrinterStyle.terminal(),
        ReceiptPrinterStyle.rounded(),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(
                textScaler: TextScaler.linear(2),
                disableAnimations: true,
              ),
              child: SingleChildScrollView(
                child: Center(
                  child: ReceiptPrinter(
                    style: style.copyWith(width: 240),
                    outputHeight: 280,
                    textDirection: TextDirection.rtl,
                    labels: const ReceiptPrinterLabels.persian(),
                    screen: const Text('Custom display'),
                    trailing: const Text('RP'),
                    child: ReceiptView.scrollable(
                      receipt: receipt,
                      formatter: ReceiptFormatter.persian(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.text('Custom display'),
          style.showScreen ? findsOneWidget : findsNothing,
        );
        expect(find.text('RP'), findsOneWidget);
        expect(
          find.bySemanticsLabel(const ReceiptPrinterLabels.persian().complete),
          findsWidgets,
        );
        expect(find.byType(ReceiptItemRow).evaluate().length, lessThan(20));
      }
      semantics.dispose();
    },
  );

  test('preset overrides keep tokens and snapshot shadows', () {
    final shadows = [const BoxShadow(blurRadius: 2)];
    final style = const ReceiptPrinterStyle.terminal()
        .copyWith(
          width: 400,
          slotHeight: 4,
          slotInset: 30,
          slotBottom: 10,
          slotColor: Colors.pink,
          showScreen: false,
          shadows: shadows,
          fontFamily: 'Example',
          statusTextStyle: const TextStyle(fontSize: 18),
          screenTextStyle: const TextStyle(fontSize: 20),
        )
        .copyWith();
    shadows.clear();
    expect(style.width, 400);
    expect(style.radius, 6);
    expect(style.screenRadius, 4);
    expect(style.screenMinHeight, 72);
    expect(style.slotHeight, 4);
    expect(style.slotInset, 30);
    expect(style.slotBottom, 10);
    expect(style.slotColor, Colors.pink);
    expect(style.showScreen, isFalse);
    expect(style.shadows, hasLength(1));
    expect(style.statusTextStyle.fontSize, 18);
    expect(style.screenTextStyle.fontSize, 20);
    expect(style.copyWith(clearFontFamily: true).fontFamily, isNull);
    expect(
      () => ReceiptPrinter(
        outputHeight: double.infinity,
        child: const SizedBox(),
      ),
      throwsAssertionError,
    );
    expect(() => ReceiptPrinterStyle(slotHeight: -1), throwsAssertionError);
  });
}
