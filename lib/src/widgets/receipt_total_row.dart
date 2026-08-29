import 'package:flutter/widgets.dart';

import '../formatting/receipt_formatter.dart';
import '../models/receipt_total.dart';
import '../theme/receipt_theme_data.dart';
import 'receipt_pair.dart';
import 'receipt_separator.dart';

/// A caller-labelled total or signed adjustment.
class ReceiptTotalRow extends StatelessWidget {
  /// No total calculations occur during rendering.
  const ReceiptTotalRow({
    required this.total,
    required this.formatter,
    super.key,
  });

  /// Summary line.
  final ReceiptTotal total;

  /// Number/currency policy.
  final ReceiptFormatter formatter;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (total.emphasized) const ReceiptSeparator(strong: true),
      ReceiptPair(
        leading: Text(total.label),
        value: total.displayValue ?? formatter.money(total.amount),
        style: total.emphasized
            ? ReceiptThemeData.of(context).totalStyle
            : null,
      ),
    ],
  );
}
