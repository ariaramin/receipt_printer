import 'package:flutter/widgets.dart';

import '../formatting/receipt_formatter.dart';
import '../models/receipt.dart';
import '../theme/receipt_theme_data.dart';
import 'receipt_builders.dart';
import 'receipt_footer.dart';
import 'receipt_header.dart';
import 'receipt_item_row.dart';
import 'receipt_pair.dart';
import 'receipt_section_view.dart';
import 'receipt_separator.dart';
import 'receipt_total_row.dart';

class ReceiptLayout extends StatelessWidget {
  const ReceiptLayout({
    required this.receipt,
    required this.formatter,
    required this.builders,
    required this.scrollable,
    this.controller,
    super.key,
  });
  final Receipt receipt;
  final ReceiptFormatter formatter;
  final ReceiptBuilders builders;
  final bool scrollable;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final count =
        receipt.items.length +
        receipt.sections.length +
        receipt.totals.length +
        receipt.metadata.length +
        3;
    if (scrollable) {
      return ListView.builder(
        controller: controller,
        primary: false,
        padding: EdgeInsets.zero,
        itemCount: count,
        itemBuilder: _entry,
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(count, (index) => _entry(context, index)),
    );
  }

  Widget _entry(BuildContext context, int index) {
    final theme = ReceiptThemeData.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: theme.itemSpacing),
      child: _content(context, index),
    );
  }

  Widget _content(BuildContext context, int index) {
    if (index == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          builders.headerBuilder?.call(context, receipt) ??
              ReceiptHeader(receipt: receipt, logo: builders.logo),
          if (receipt.items.isNotEmpty) _separator(context),
        ],
      );
    }
    var offset = index - 1;
    if (offset < receipt.items.length) {
      final item = receipt.items[offset];
      return builders.itemBuilder?.call(context, item, offset) ??
          ReceiptItemRow(item: item, formatter: formatter);
    }
    offset -= receipt.items.length;
    if (offset == 0) {
      return Column(
        children: [
          if (builders.afterItems != null) builders.afterItems!,
          if (receipt.items.isNotEmpty) _separator(context),
        ],
      );
    }
    offset--;
    if (offset < receipt.sections.length) {
      return ReceiptSectionView(section: receipt.sections[offset]);
    }
    offset -= receipt.sections.length;
    if (offset < receipt.totals.length) {
      final total = receipt.totals[offset];
      return builders.totalBuilder?.call(context, total, offset) ??
          ReceiptTotalRow(total: total, formatter: formatter);
    }
    offset -= receipt.totals.length;
    if (offset < receipt.metadata.length) {
      final row = receipt.metadata[offset];
      return ReceiptPair(leading: Text(row.label), value: row.value);
    }
    return builders.footerBuilder?.call(context, receipt) ??
        ReceiptFooter(receipt: receipt, builders: builders);
  }

  Widget _separator(BuildContext context) =>
      builders.separatorBuilder?.call(context) ?? const ReceiptSeparator();
}
