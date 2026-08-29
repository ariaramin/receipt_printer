import 'package:flutter/widgets.dart';

import '../models/receipt.dart';
import '../theme/receipt_theme_data.dart';
import 'receipt_builders.dart';
import 'receipt_code_view.dart';

/// Closing message and app-owned machine-readable-code areas.
class ReceiptFooter extends StatelessWidget {
  /// Custom code widgets must supply their own meaningful semantics.
  const ReceiptFooter({
    required this.receipt,
    required this.builders,
    super.key,
  });

  /// Closing message.
  final Receipt receipt;

  /// Optional QR/barcode slots.
  final ReceiptBuilders builders;

  @override
  Widget build(BuildContext context) {
    final theme = ReceiptThemeData.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (receipt.footer != null)
          Text(
            receipt.footer!,
            textAlign: theme.footerAlignment,
            style: theme.footerStyle,
          ),
        if (receipt.code != null)
          Padding(
            padding: EdgeInsets.only(top: theme.sectionSpacing),
            child: ReceiptCodeView(code: receipt.code!),
          ),
        if (builders.qrCode != null)
          Padding(
            padding: EdgeInsets.only(top: theme.sectionSpacing),
            child: builders.qrCode,
          ),
        if (builders.barcode != null)
          Padding(
            padding: EdgeInsets.only(top: theme.sectionSpacing),
            child: builders.barcode,
          ),
      ],
    );
  }
}
