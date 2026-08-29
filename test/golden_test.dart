import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';

void main() {
  setUpAll(() async {
    final bytes = await File('example/assets/fonts/Vazirmatn-Regular.ttf')
        .readAsBytes();
    await (FontLoader(
      'Vazirmatn',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  });
  const cases = [
    'default',
    'persian_rtl',
    'english_ltr',
    'english_rtl',
    'long',
    'custom',
    'light',
    'dark',
    'narrow',
    'wide',
    'machine_complete',
    'machine_processing',
    'machine_printing',
    'machine_compact',
    'machine_terminal',
    'machine_rounded',
    'paper_straight',
    'paper_scalloped',
    'paper_torn',
    'paper_ticket',
  ];
  for (final name in cases) {
    testWidgets('golden $name', (tester) async {
      final rtl = name.endsWith('_rtl');
      final persian = name == 'persian_rtl';
      final machine = name.startsWith('machine');
      final dark = name == 'dark';
      final custom = name == 'custom';
      final shape = switch (name) {
        'paper_straight' => ReceiptPaperShape.straight,
        'paper_scalloped' => ReceiptPaperShape.scalloped,
        'paper_torn' => ReceiptPaperShape.torn,
        'paper_ticket' => ReceiptPaperShape.ticket,
        _ => ReceiptPaperShape.serrated,
      };
      final shell = switch (name) {
        'machine_compact' => const ReceiptPrinterStyle.compact(),
        'machine_terminal' => const ReceiptPrinterStyle.terminal(),
        'machine_rounded' => const ReceiptPrinterStyle.rounded(),
        _ => const ReceiptPrinterStyle(),
      };
      final capture = GlobalKey();
      await tester.binding.setSurfaceSize(
        Size(
          520,
          name == 'long'
              ? 1500
              : name == 'narrow'
              ? 700
              : machine
              ? 620
              : 500,
        ),
      );
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final receipt = Receipt(
        title: persian
            ? '\u0641\u0631\u0648\u0634\u06af\u0627\u0647 \u06a9\u0627\u063a\u0630'
            : 'CORNER GOODS',
        subtitle: persian
            ? '\u0631\u0633\u06cc\u062f \u062e\u0631\u06cc\u062f \u0634\u0645\u0627'
            : 'Small things, thoughtfully chosen.',
        items: List.generate(
          name == 'long' ? 12 : 2,
          (i) => ReceiptItem(
            title: persian
                ? '\u0642\u0647\u0648\u0647 / Coffee ${i + 1}'
                : 'Everyday notebook ${i + 1}',
            unitPrice: persian ? 125000 : 1250,
            quantityMillis: 1500,
          ),
        ),
        totals: [
          ReceiptTotal(
            label: persian ? '\u062a\u062e\u0641\u06cc\u0641' : 'Discount',
            amount: persian ? -25000 : -250,
          ),
          ReceiptTotal(
            label: persian
                ? '\u0645\u0628\u0644\u063a \u067e\u0631\u062f\u0627\u062e\u062a\u06cc'
                : 'TOTAL',
            amount: name == 'long'
                ? 22250
                : persian
                ? 350000
                : 3500,
            emphasized: true,
          ),
        ],
        metadata: [
          ReceiptMetadata(
            label: persian ? '\u0633\u0641\u0627\u0631\u0634' : 'Order',
            value: '2481',
          ),
        ],
        footer: persian
            ? '\u0633\u067e\u0627\u0633 \u0627\u0632 \u062e\u0631\u06cc\u062f \u0634\u0645\u0627'
            : 'Thank you. See you again soon.',
      );
      final view = ReceiptView(
        receipt: receipt,
        formatter: persian
            ? ReceiptFormatter.persian()
            : ReceiptFormatter(
                currency: r'$',
                currencyPosition: ReceiptCurrencyPosition.prefix,
                currencySpacing: '',
              ),
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        theme: ReceiptThemeData(
          amountTextDirection: name == 'english_rtl' ? TextDirection.ltr : null,
          width: name == 'narrow'
              ? 180
              : name == 'wide'
              ? 440
              : 320,
          paperShape: shape,
          toothDepth: name.startsWith('paper_') ? 12 : 5,
          teeth: name.startsWith('paper_') ? 14 : 40,
          borderRadius: shape == ReceiptPaperShape.ticket
              ? BorderRadius.circular(12)
              : BorderRadius.zero,
          bodyStyle: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 12,
            height: 1.5,
          ),
          topShade: machine,
          backgroundColor: custom
              ? const Color(0xff182e2a)
              : dark
              ? const Color(0xfff4f0e7)
              : const Color(0xfffffdf7),
          foregroundColor: custom
              ? const Color(0xffedf4df)
              : const Color(0xff282722),
          dividerStyle: custom
              ? ReceiptDividerStyle.dotted
              : ReceiptDividerStyle.dashed,
        ),
      );
      final stage = name == 'machine_processing'
          ? ReceiptPrinterStage.processing
          : name == 'machine_printing'
          ? ReceiptPrinterStage.printing
          : ReceiptPrinterStage.complete;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Vazirmatn'),
          home: RepaintBoundary(
            key: capture,
            child: ColoredBox(
              color: dark ? const Color(0xff1d211d) : const Color(0xffe8e9e1),
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: machine
                      ? ReceiptPrinter(
                          stage: stage,
                          style: shell.copyWith(fontFamily: 'Vazirmatn'),
                          child: view,
                        )
                      : view,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1200));
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(capture),
        matchesGoldenFile('goldens/$name.png'),
      );
    }, tags: 'golden');
  }
}
