import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';

Widget host(Widget child, {double scale = 1}) => MaterialApp(
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: Center(child: child),
    ),
  ),
);

void main() {
  testWidgets(
    'long currency total uses full width instead of splitting its suffix',
    (tester) async {
      await tester.pumpWidget(
        host(
          ReceiptView(
            textDirection: TextDirection.rtl,
            formatter: ReceiptFormatter.persian(),
            receipt: Receipt(
              totals: [
                ReceiptTotal(
                  label: '\u067e\u0631\u062f\u0627\u062e\u062a\u06cc',
                  amount: 400000,
                  emphasized: true,
                ),
              ],
            ),
          ),
        ),
      );
      final label = tester.getRect(
        find.text('\u067e\u0631\u062f\u0627\u062e\u062a\u06cc'),
      );
      final value = tester.getRect(
        find.text(
          '\u06f4\u06f0\u06f0\u066c\u06f0\u06f0\u06f0\u00a0\u062a\u0648\u0645\u0627\u0646',
        ),
      );
      expect(value.top, greaterThanOrEqualTo(label.bottom));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('LTR and custom sections preserve reading order', (tester) async {
    await tester.pumpWidget(
      host(
        ReceiptView(
          textDirection: TextDirection.ltr,
          receipt: Receipt(
            items: [ReceiptItem(title: 'Notebook', unitPrice: 800)],
            sections: [
              ReceiptSection(
                title: 'Delivery',
                rows: const [
                  ReceiptMetadata(label: 'Door', value: 'Second floor\nRoom 4'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.getCenter(find.text('Notebook')).dx,
      lessThan(tester.getCenter(find.text('8.00')).dx),
    );
    expect(find.text('Second floor\nRoom 4'), findsOneWidget);
    expect(find.text('Delivery'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Persian content and totals use logical columns', (tester) async {
    final receipt = Receipt(
      title: '\u0641\u0631\u0648\u0634\u06af\u0627\u0647',
      items: [
        ReceiptItem(
          title: '\u0642\u0647\u0648\u0647 Coffee ☕',
          unitPrice: 120000,
          quantityMillis: 2000,
        ),
      ],
      totals: [
        ReceiptTotal(
          label: '\u0645\u0628\u0644\u063a \u067e\u0631\u062f\u0627\u062e\u062a\u06cc',
          amount: 240000,
        ),
      ],
      metadata: const [
        ReceiptMetadata(
          label: '\u0646\u0634\u0627\u0646\u06cc',
          value: '\u062a\u0647\u0631\u0627\u0646\n\u062e\u06cc\u0627\u0628\u0627\u0646 \u0646\u0645\u0648\u0646\u0647',
        ),
      ],
    );
    await tester.pumpWidget(
      host(
        ReceiptView(
          receipt: receipt,
          textDirection: TextDirection.rtl,
          formatter: ReceiptFormatter.persian(),
        ),
      ),
    );
    expect(
      find.text('\u0641\u0631\u0648\u0634\u06af\u0627\u0647'),
      findsOneWidget,
    );
    expect(
      find.text(
        '\u06f2\u06f4\u06f0\u066c\u06f0\u06f0\u06f0\u00a0\u062a\u0648\u0645\u0627\u0646',
      ),
      findsNWidgets(2),
    );
    expect(
      tester.getCenter(find.text('\u0642\u0647\u0648\u0647 Coffee ☕')).dx,
      greaterThan(
        tester
            .getCenter(
              find
                  .text(
                    '\u06f2\u06f4\u06f0\u066c\u06f0\u06f0\u06f0\u00a0\u062a\u0648\u0645\u0627\u0646',
                  )
                  .first,
            )
            .dx,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow and large-text receipts wrap without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        SingleChildScrollView(
          child: SizedBox(
            width: 160,
            child: ReceiptView(
              receipt: Receipt(
                items: [
                  ReceiptItem(
                    title: '\u0646\u0627\u0645 \u0628\u0633\u06cc\u0627\u0631 \u0628\u0644\u0646\u062f \u0645\u062d\u0635\u0648\u0644 \u0628\u0627 \u062a\u0648\u0636\u06cc\u062d\u0627\u062a\nCoffee English ☕',
                    unitPrice: 9007199254740991,
                  ),
                ],
                totals: [
                  ReceiptTotal(
                    label: 'Total',
                    amount: 9007199254740991,
                    emphasized: true,
                  ),
                ],
              ),
            ),
          ),
        ),
        scale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('custom builders replace all default parts', (tester) async {
    final receipt = Receipt(
      items: [ReceiptItem(title: 'A', unitPrice: 1)],
      totals: [ReceiptTotal(label: 'Total', amount: 1)],
    );
    await tester.pumpWidget(
      host(
        ReceiptView(
          receipt: receipt,
          theme: const ReceiptThemeData(backgroundColor: Colors.pink),
          builders: ReceiptBuilders(
            headerBuilder: (_, _) => const Text('header'),
            itemBuilder: (_, _, _) => const Text('item'),
            totalBuilder: (_, _, _) => const Text('total'),
            footerBuilder: (_, _) => const Text('footer'),
            separatorBuilder: (_) => const Text('rule'),
          ),
        ),
      ),
    );
    for (final text in ['header', 'item', 'total', 'footer']) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.text('rule'), findsNWidgets(2));
    expect(find.text('A'), findsNothing);
  });

  testWidgets('1000 rows are lazy and scroll to the final item', (
    tester,
  ) async {
    var builds = 0;
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final receipt = Receipt(
      items: List.generate(
        1000,
        (i) => ReceiptItem(title: 'Item $i', unitPrice: i),
      ),
    );
    await tester.pumpWidget(
      host(
        SizedBox(
          height: 400,
          child: ReceiptView.scrollable(
            receipt: receipt,
            controller: scroll,
            builders: ReceiptBuilders(
              itemBuilder: (_, item, _) {
                builds++;
                return SizedBox(height: 40, child: Text(item.title));
              },
            ),
          ),
        ),
      ),
    );
    expect(builds, lessThan(30));
    await tester.scrollUntilVisible(
      find.text('Item 999'),
      500,
      scrollable: find.byType(Scrollable),
      maxScrolls: 120,
    );
    expect(find.text('Item 999'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty optional sections and semantic labels are valid', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(host(ReceiptView(receipt: Receipt())));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      host(
        ReceiptView(
          receipt: Receipt(
            items: [
              ReceiptItem(
                title: 'Coffee',
                unitPrice: 200,
                semanticLabel: 'Two dollars for coffee',
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Two dollars for coffee'), findsOneWidget);
    semantics.dispose();
  });
}
