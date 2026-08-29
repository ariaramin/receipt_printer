import 'package:flutter/widgets.dart';

import '../rendering/separator_painter.dart';
import '../theme/receipt_theme_data.dart';

/// A decorative rule excluded from accessibility traversal.
class ReceiptSeparator extends StatelessWidget {
  /// Uses receipt theme tokens unless [strong] is requested.
  const ReceiptSeparator({this.strong = false, super.key});

  /// A solid, double-thickness ink rule for emphasized totals.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = ReceiptThemeData.of(context);
    final thickness = theme.dividerThickness * (strong ? 2 : 1);
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: theme.sectionSpacing / 2),
        child: CustomPaint(
          size: Size(double.infinity, thickness),
          painter: SeparatorPainter(
            strong ? theme.foregroundColor : theme.dividerColor,
            thickness,
            strong ? ReceiptDividerStyle.solid : theme.dividerStyle,
          ),
        ),
      ),
    );
  }
}
