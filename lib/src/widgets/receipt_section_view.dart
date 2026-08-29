import 'package:flutter/widgets.dart';

import '../models/receipt_section.dart';
import '../theme/receipt_theme_data.dart';
import 'receipt_pair.dart';

class ReceiptSectionView extends StatelessWidget {
  const ReceiptSectionView({required this.section, super.key});
  final ReceiptSection section;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (section.title != null)
        Semantics(
          header: true,
          child: Text(
            section.title!,
            style:
                ReceiptThemeData.of(context).sectionTitleStyle ??
                ReceiptThemeData.of(context).titleStyle,
          ),
        ),
      ...section.rows.map(
        (row) => Padding(
          padding: EdgeInsets.only(
            top: ReceiptThemeData.of(context).itemSpacing,
          ),
          child: ReceiptPair(leading: Text(row.label), value: row.value),
        ),
      ),
    ],
  );
}
