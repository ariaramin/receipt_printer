import 'package:flutter/widgets.dart';

import '../formatting/receipt_formatter.dart';
import '../models/receipt_item.dart';
import '../theme/receipt_theme_data.dart';
import 'receipt_pair.dart';

/// Default accessible, wrapping product line.
class ReceiptItemRow extends StatelessWidget {
  /// Formatting is supplied explicitly so application localization can extend it.
  const ReceiptItemRow({
    required this.item,
    required this.formatter,
    super.key,
  });

  /// Line to render.
  final ReceiptItem item;

  /// Number/currency policy.
  final ReceiptFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final theme = ReceiptThemeData.of(context);
    return ReceiptPair(
      value: formatter.money(item.amount),
      semanticLabel: item.semanticLabel,
      leading: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700)),
          if (item.description != null) Text(item.description!),
          Text(
            formatter.itemDetail(item.quantityMillis, item.unitPrice),
            style: theme.footerStyle,
          ),
        ],
      ),
    );
  }
}
