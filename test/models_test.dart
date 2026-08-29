import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';

void main() {
  test('rounding boundary, zero precision and custom separators', () {
    expect(
      ReceiptItem(title: 'A', unitPrice: 1, quantityMillis: 499).amount,
      0,
    );
    expect(
      ReceiptItem(title: 'A', unitPrice: 1, quantityMillis: 500).amount,
      1,
    );
    final euro = ReceiptFormatter(
      currency: 'EUR',
      groupSeparator: '.',
      decimalSeparator: ',',
    );
    expect(euro.money(123456), '1.234,56\u00a0EUR');
    expect(ReceiptFormatter(decimalDigits: 0).money(1234), '1,234');
    expect(ReceiptFormatter(decimalDigits: 6).money(1), '0.000001');
    expect(ReceiptFormatter(groupSeparator: '').money(123456), '1234.56');
    expect(() => ReceiptTotal(label: ' ', amount: 0), throwsArgumentError);
    expect(
      () => Receipt(
        items: [
          ReceiptItem(title: 'A', unitPrice: 9007199254740991),
          ReceiptItem(title: 'B', unitPrice: 1),
        ],
      ),
      throwsArgumentError,
    );
  });
  test('line amounts use exact thousandths and round half up', () {
    expect(
      ReceiptItem(title: 'Coffee', unitPrice: 199, quantityMillis: 1500).amount,
      299,
    );
    expect(ReceiptItem(title: 'Free', unitPrice: 0).amount, 0);
    expect(() => ReceiptItem(title: '', unitPrice: 1), throwsArgumentError);
    expect(() => ReceiptItem(title: 'A', unitPrice: -1), throwsArgumentError);
    expect(
      () => ReceiptItem(title: 'A', unitPrice: 1, quantityMillis: 0),
      throwsArgumentError,
    );
    expect(
      () => ReceiptItem(title: 'A', unitPrice: 9007199254740992),
      throwsArgumentError,
    );
    expect(
      () => ReceiptItem(
        title: 'A',
        unitPrice: 9007199254740991,
        quantityMillis: 2000,
      ),
      throwsArgumentError,
    );
  });

  test('receipts snapshot lists and calculate only item subtotal', () {
    final items = [ReceiptItem(title: 'A', unitPrice: 100)];
    final receipt = Receipt(
      items: items,
      totals: [
        ReceiptTotal(label: 'Discount', amount: -25),
        ReceiptTotal(label: 'Paid', amount: 75, emphasized: true),
      ],
    );
    items.clear();
    expect(receipt.subtotal, 100);
    expect(() => receipt.items.clear(), throwsUnsupportedError);
    expect(receipt.totals.last.amount, 75);
  });

  test('formatting supports exact signed money and Persian quantities', () {
    final usd = ReceiptFormatter(
      currency: r'$',
      decimalDigits: 2,
      currencyPosition: ReceiptCurrencyPosition.prefix,
      currencySpacing: '',
    );
    expect(usd.money(123456), r'$1,234.56');
    expect(usd.money(-25), r'-$0.25');
    expect(usd.money(0), r'$0.00');
    expect(usd.quantity(1250), '1.25');
    expect(usd.quantity(1000), '1');
    final fa = ReceiptFormatter.persian();
    expect(
      fa.money(120000),
      '\u06f1\u06f2\u06f0\u066c\u06f0\u06f0\u06f0\u00a0\u062a\u0648\u0645\u0627\u0646',
    );
    expect(fa.quantity(1001), '\u06f1\u066b\u06f0\u06f0\u06f1');
    expect(usd.money(9007199254740991), r'$90,071,992,547,409.91');
    expect(() => ReceiptFormatter(decimalDigits: 7), throwsArgumentError);
    expect(() => usd.money(9007199254740992), throwsArgumentError);
  });

  test('models support copyWith, equality, hashCode and toString', () {
    final item1 = ReceiptItem(
      title: 'Latte',
      unitPrice: 450,
      quantityMillis: 1000,
    );
    final item2 = item1.copyWith(unitPrice: 500);
    final item3 = ReceiptItem(
      title: 'Latte',
      unitPrice: 450,
      quantityMillis: 1000,
    );

    expect(item1, equals(item3));
    expect(item1.hashCode, equals(item3.hashCode));
    expect(item1, isNot(equals(item2)));
    expect(item1.toString(), contains('Latte'));

    final total1 = ReceiptTotal(label: 'TOTAL', amount: 950, emphasized: true);
    final total2 = total1.copyWith(amount: 1000);
    final total3 = ReceiptTotal(label: 'TOTAL', amount: 950, emphasized: true);

    expect(total1, equals(total3));
    expect(total1.hashCode, equals(total3.hashCode));
    expect(total1, isNot(equals(total2)));
    expect(total1.toString(), contains('TOTAL'));

    const meta1 = ReceiptMetadata(label: 'Cashier', value: 'Alex');
    final meta2 = meta1.copyWith(value: 'Sam');
    const meta3 = ReceiptMetadata(label: 'Cashier', value: 'Alex');

    expect(meta1, equals(meta3));
    expect(meta1.hashCode, equals(meta3.hashCode));
    expect(meta1, isNot(equals(meta2)));
    expect(meta1.toString(), contains('Cashier'));

    final section1 = ReceiptSection(title: 'Info', rows: [meta1]);
    final section2 = section1.copyWith(title: 'Other');
    final section3 = ReceiptSection(title: 'Info', rows: [meta3]);

    expect(section1, equals(section3));
    expect(section1.hashCode, equals(section3.hashCode));
    expect(section1, isNot(equals(section2)));
    expect(section1.toString(), contains('Info'));

    final receipt1 = Receipt(
      title: 'Cafe',
      items: [item1],
      totals: [total1],
      metadata: [meta1],
      sections: [section1],
    );
    final receipt2 = receipt1.copyWith(title: 'New Cafe');
    final receipt3 = Receipt(
      title: 'Cafe',
      items: [item3],
      totals: [total3],
      metadata: [meta3],
      sections: [section3],
    );

    expect(receipt1, equals(receipt3));
    expect(receipt1.hashCode, equals(receipt3.hashCode));
    expect(receipt1, isNot(equals(receipt2)));
    expect(receipt1.toString(), contains('Cafe'));

    final formatter1 = ReceiptFormatter(currency: 'USD', decimalDigits: 2);
    final formatter2 = formatter1.copyWith(currency: 'EUR');
    final formatter3 = ReceiptFormatter(currency: 'USD', decimalDigits: 2);

    expect(formatter1, equals(formatter3));
    expect(formatter1.hashCode, equals(formatter3.hashCode));
    expect(formatter1, isNot(equals(formatter2)));
    expect(formatter1.toString(), contains('USD'));

    const edge1 = ReceiptPaperEdge(
      shape: ReceiptPaperEdgeShape.softTorn,
      depth: 6,
    );
    final edge2 = edge1.copyWith(depth: 10);
    const edge3 = ReceiptPaperEdge(
      shape: ReceiptPaperEdgeShape.softTorn,
      depth: 6,
    );

    expect(edge1, equals(edge3));
    expect(edge1.hashCode, equals(edge3.hashCode));
    expect(edge1, isNot(equals(edge2)));
    expect(edge1.toString(), contains('softTorn'));

    const shadow1 = ReceiptPaperShadowStyle(opacity: 0.2, blurRadius: 10);
    final shadow2 = shadow1.copyWith(opacity: 0.5);
    const shadow3 = ReceiptPaperShadowStyle(opacity: 0.2, blurRadius: 10);

    expect(shadow1, equals(shadow3));
    expect(shadow1.hashCode, equals(shadow3.hashCode));
    expect(shadow1, isNot(equals(shadow2)));
    expect(shadow1.toString(), contains('blur: 10.0'));

    const paper1 = ReceiptPaperStyle(
      heightMode: ReceiptPaperHeightMode.content,
      topEdge: edge1,
      shadow: shadow1,
    );
    final paper2 = paper1.copyWith(height: 600);
    const paper3 = ReceiptPaperStyle(
      heightMode: ReceiptPaperHeightMode.content,
      topEdge: edge3,
      shadow: shadow3,
    );

    expect(paper1, equals(paper3));
    expect(paper1.hashCode, equals(paper3.hashCode));
    expect(paper1, isNot(equals(paper2)));
    expect(paper1.toString(), contains('ReceiptPaperStyle'));
  });
}
