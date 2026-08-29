import 'package:flutter/material.dart';

import '../formatting/receipt_formatter.dart';
import '../models/receipt.dart';
import '../theme/receipt_theme_data.dart';
import '../theme/receipt_paper_style.dart';
import 'receipt_builders.dart';
import 'receipt_layout.dart';
import 'receipt_paper.dart';

/// A static document or lazy viewport, without printer hardware or animation.
class ReceiptView extends StatelessWidget {
  /// Fully builds the document for embedding or bounded PNG capture.
  const ReceiptView({
    required this.receipt,
    this.formatter,
    this.theme,
    this.textDirection,
    this.builders = const ReceiptBuilders(),
    this.paperStyle,
    super.key,
  }) : scrollable = false,
       controller = null;

  /// Legacy lazy viewport. The parent must provide bounded height.
  /// Prefer the natural constructor with an outer canvas for full-height paper
  /// and complete capture. This viewport intentionally captures visible rows only.
  const ReceiptView.scrollable({
    required this.receipt,
    this.formatter,
    this.theme,
    this.textDirection,
    this.builders = const ReceiptBuilders(),
    this.controller,
    this.paperStyle,
    super.key,
  }) : scrollable = true;

  /// Immutable content.
  final Receipt receipt;

  /// Formatter override; default has two decimals and no currency label.
  final ReceiptFormatter? formatter;

  /// Local tokens; otherwise resolves [ReceiptThemeData.of].
  final ReceiptThemeData? theme;

  /// Optional natural/fixed-target sheet, edge and contour-shadow configuration.
  final ReceiptPaperStyle? paperStyle;

  /// Explicit document direction; null inherits the surrounding direction.
  final TextDirection? textDirection;

  /// Optional composition points.
  final ReceiptBuilders builders;

  /// Whether this view lazily builds a finite-height viewport.
  final bool scrollable;

  /// Optional externally owned scroll controller; never disposed by this view.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final style = theme ?? ReceiptThemeData.of(context);
    return Directionality(
      textDirection:
          textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr,
      child: SizedBox(
        width: style.width,
        child: ReceiptPaper(
          theme: style,
          paperStyle: paperStyle,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: ReceiptLayout(
              receipt: receipt,
              formatter: formatter ?? ReceiptFormatter(),
              builders: builders,
              scrollable: scrollable,
              controller: controller,
            ),
          ),
        ),
      ),
    );
  }
}
