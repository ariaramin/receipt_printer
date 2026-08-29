import 'package:flutter/widgets.dart';

import '../models/receipt.dart';
import '../models/receipt_item.dart';
import '../models/receipt_total.dart';

/// Overrides a whole header or footer.
typedef ReceiptPartBuilder = Widget Function(
  BuildContext context,
  Receipt receipt,
);

/// Overrides one purchased line. The index is stable within the receipt.
typedef ReceiptItemBuilder = Widget Function(
  BuildContext context,
  ReceiptItem item,
  int index,
);

/// Overrides one summary row.
typedef ReceiptTotalBuilder = Widget Function(
  BuildContext context,
  ReceiptTotal total,
  int index,
);

/// Optional customization slots. Applications own semantics for custom widgets.
@immutable
final class ReceiptBuilders {
  /// All overrides are optional; defaults render the complete typed document.
  const ReceiptBuilders({
    this.headerBuilder,
    this.itemBuilder,
    this.totalBuilder,
    this.footerBuilder,
    this.separatorBuilder,
    this.logo,
    this.afterItems,
    this.qrCode,
    this.barcode,
  });

  /// Replaces the merchant heading, including the logo slot.
  final ReceiptPartBuilder? headerBuilder;

  /// Replaces an item row.
  final ReceiptItemBuilder? itemBuilder;

  /// Replaces a total row.
  final ReceiptTotalBuilder? totalBuilder;

  /// Replaces the closing message, including code slots.
  final ReceiptPartBuilder? footerBuilder;

  /// Replaces normal separators; emphasized totals retain their strong rule.
  final WidgetBuilder? separatorBuilder;

  /// Optional merchant mark; provide an accessible label when meaningful.
  final Widget? logo;

  /// Arbitrary rows between purchased items and custom sections.
  final Widget? afterItems;

  /// App-provided QR widget. Use Receipt.code for built-in QR encoding.
  final Widget? qrCode;

  /// App-provided barcode widget. Use Receipt.code for built-in Code 128.
  final Widget? barcode;
}
