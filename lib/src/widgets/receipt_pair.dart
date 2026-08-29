import 'package:flutter/widgets.dart';

import '../theme/receipt_theme_data.dart';

/// Internal responsive two-column row shared by all receipt sections.
class ReceiptPair extends StatelessWidget {
  const ReceiptPair({
    required this.leading,
    required this.value,
    this.style,
    this.semanticLabel,
    super.key,
  });
  final Widget leading;
  final String value;
  final TextStyle? style;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ReceiptThemeData.of(context);
    final amount = Text(
      value,
      style: style,
      textAlign: TextAlign.end,
      textDirection: theme.amountTextDirection,
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: MergeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final largeText = MediaQuery.textScalerOf(context).scale(14) / 14;
            final available = (constraints.maxWidth - theme.itemSpacing) * .4;
            final measure = TextPainter(
              text: TextSpan(
                text: value,
                style: DefaultTextStyle.of(context).style.merge(style),
              ),
              textDirection:
                  theme.amountTextDirection ?? Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              maxLines: 1,
            )..layout();
            final needsStack =
                constraints.maxWidth < 200 * largeText ||
                measure.width > available;
            measure.dispose();
            if (needsStack) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  leading,
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: amount,
                  ),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: leading),
                SizedBox(width: theme.itemSpacing),
                Expanded(flex: 2, child: amount),
              ],
            );
          },
        ),
      ),
    );
  }
}
