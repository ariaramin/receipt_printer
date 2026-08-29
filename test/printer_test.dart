import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';

Widget printer(ReceiptPrinterStage stage, {bool reduced = false}) =>
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: SingleChildScrollView(
          child: ReceiptPrinter(
            stage: stage,
            child: const ReceiptPaper(
              child: SizedBox(height: 200, child: Text('Receipt body')),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('bounded printer keeps 1000 rows lazy and shell stationary', (
    tester,
  ) async {
    final scroll = ScrollController();
    final built = <int>{};
    final receipt = Receipt(
      items: List.generate(
        1000,
        (i) => ReceiptItem(title: 'Item $i', unitPrice: 100),
      ),
    );
    Widget surface(ReceiptPrinterStage stage) => MaterialApp(
      home: SingleChildScrollView(
        child: Center(
          child: ReceiptPrinter(
            stage: stage,
            outputHeight: 360,
            child: ReceiptView.scrollable(
              receipt: receipt,
              controller: scroll,
              builders: ReceiptBuilders(
                itemBuilder: (_, item, index) {
                  built.add(index);
                  return SizedBox(height: 40, child: Text(item.title));
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(surface(ReceiptPrinterStage.complete));
    expect(tester.takeException(), isNull);
    expect(built.length, lessThan(30));
    final shell = tester.getTopLeft(find.text('Payment approved').first);
    await tester.drag(find.byType(ListView), const Offset(0, -240));
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(0));
    expect(tester.getTopLeft(find.text('Payment approved').first), shell);
    final offset = scroll.offset;
    await tester.pumpWidget(surface(ReceiptPrinterStage.processing));
    await tester.pumpWidget(surface(ReceiptPrinterStage.printing));
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pumpWidget(surface(ReceiptPrinterStage.complete));
    expect(scroll.offset, offset);
    expect(built.length, lessThan(40));
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    // The estimate converges when the last variable-height entries are laid out.
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('Item 999'), findsOneWidget);
    // Variable-height jumps can measure intervening rows; only nearby rows stay mounted.
    expect(find.textContaining('Item ').evaluate().length, lessThan(30));
    await tester.pumpWidget(const SizedBox());
    scroll.dispose();
    expect(tester.takeException(), isNull);
  });
  final feed = find.descendant(
    of: find.byType(ReceiptPrinter),
    matching: find.byType(SlideTransition),
  );
  testWidgets('feed follows stages and does not replay on rebuild', (
    tester,
  ) async {
    await tester.pumpWidget(printer(ReceiptPrinterStage.processing));
    Offset offset() => tester.widget<SlideTransition>(feed).position.value;
    expect(offset().dy, closeTo(-.96, .001));
    await tester.pumpWidget(printer(ReceiptPrinterStage.printing));
    await tester.pump(const Duration(milliseconds: 1200));
    expect(offset().dy, closeTo(-.49, .01));
    await tester.pumpWidget(printer(ReceiptPrinterStage.printing));
    expect(offset().dy, closeTo(-.49, .01));
    await tester.pump(const Duration(milliseconds: 1200));
    expect(offset(), Offset.zero);
    await tester.pumpWidget(printer(ReceiptPrinterStage.processing));
    expect(offset().dy, closeTo(-.96, .001));
    await tester.pumpWidget(printer(ReceiptPrinterStage.complete));
    expect(offset(), Offset.zero);
    await tester.pumpAndSettle();
  });

  testWidgets('reduced motion disables feed and spinner; disposal is safe', (
    tester,
  ) async {
    await tester.pumpWidget(
      printer(ReceiptPrinterStage.printing, reduced: true),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<SlideTransition>(feed).position.value, Offset.zero);
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .value,
      .7,
    );
    await tester.pumpWidget(printer(ReceiptPrinterStage.processing));
    await tester.pumpWidget(printer(ReceiptPrinterStage.printing));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('unfinished receipt is excluded from semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(printer(ReceiptPrinterStage.processing));
    expect(find.bySemanticsLabel('Receipt body'), findsNothing);
    expect(find.bySemanticsLabel('Processing payment'), findsWidgets);
    await tester.pumpWidget(printer(ReceiptPrinterStage.complete));
    expect(find.bySemanticsLabel('Receipt body'), findsOneWidget);
    semantics.dispose();
  });
}
