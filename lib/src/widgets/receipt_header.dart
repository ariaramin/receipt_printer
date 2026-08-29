import 'package:flutter/widgets.dart';

import '../models/receipt.dart';
import '../theme/receipt_theme_data.dart';

/// Default merchant heading and optional mark.
class ReceiptHeader extends StatelessWidget {
  /// Creates a heading without inventing labels for absent fields.
  const ReceiptHeader({required this.receipt, this.logo, super.key});

  /// Document header fields.
  final Receipt receipt;

  /// Optional application-owned logo.
  final Widget? logo;

  @override
  Widget build(BuildContext context) {
    final theme = ReceiptThemeData.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?logo,
        if (receipt.title != null)
          Semantics(
            header: true,
            child: Text(
              receipt.title!,
              textAlign: theme.headerAlignment,
              style: theme.titleStyle,
            ),
          ),
        if (receipt.subtitle != null)
          Text(receipt.subtitle!, textAlign: theme.headerAlignment),
      ],
    );
  }
}
