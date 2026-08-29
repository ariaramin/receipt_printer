import 'package:flutter/material.dart';

import '../rendering/paper_edge.dart';
import '../rendering/paper_contour.dart';
import '../rendering/paper_surface.dart';
import '../theme/receipt_paper_style.dart';
import '../theme/receipt_theme_data.dart';
import '../theme/receipt_preset_scope.dart';
import '../interaction/receipt_tear_scope.dart';

/// A reusable shaped paper surface for typed or completely custom content.
class ReceiptPaper extends StatelessWidget {
  /// The child owns its layout; paper adds the theme's content padding.
  const ReceiptPaper({
    required this.child,
    this.theme,
    this.paperStyle,
    super.key,
  });

  /// Arbitrary receipt content.
  final Widget child;

  /// Local appearance override.
  final ReceiptThemeData? theme;

  /// Optional content-height, independent edges and contour-shadow tokens.
  /// Null preserves legacy theme edge configuration.
  final ReceiptPaperStyle? paperStyle;

  @override
  Widget build(BuildContext context) {
    final style = theme ?? ReceiptThemeData.of(context);
    final host = Theme.of(context);
    final paper = paperStyle ?? ReceiptPresetScope.maybeOf(context);
    final tear = ReceiptTearScope.maybeOf(context);
    final torn = tear?.separated ?? false;
    final contour = paper == null && !torn
        ? PaperEdge(
            style.toothDepth,
            style.teeth,
            style.borderRadius,
            style.paperShape,
          )
        : PaperContour(
            torn ? tear!.config.tearEdge : paper!.topEdge,
            paper?.bottomEdge ??
                ReceiptPaperEdge(
                  shape: switch (style.paperShape.name) {
                    'straight' => ReceiptPaperEdgeShape.straight,
                    'scalloped' => ReceiptPaperEdgeShape.scalloped,
                    'torn' => ReceiptPaperEdgeShape.softTorn,
                    'ticket' => ReceiptPaperEdgeShape.ticket,
                    _ => ReceiptPaperEdgeShape.zigzag,
                  },
                  depth: style.toothDepth,
                  frequency: style.teeth,
                ),
            style.borderRadius,
            topInset: torn ? tear!.config.tearOffset : 0,
          );
    return CustomPaint(
      painter: PaperSurface(
        contour: contour,
        color: style.backgroundColor,
        border: style.border,
        shadows: style.shadows,
        paperStyle: paper,
      ),
      foregroundPainter: PaperSurface(
        contour: contour,
        color: style.backgroundColor,
        border: style.border,
        shadows: style.shadows,
        paperStyle: paper,
        foreground: true,
      ),
      child: ClipPath(
        clipper: contour,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: paper == null
                ? 0
                : (paper.heightMode == ReceiptPaperHeightMode.fixed
                      ? (paper.height > paper.minHeight
                            ? paper.height
                            : paper.minHeight)
                      : paper.minHeight),
          ),
          child: DefaultTextStyle(
            style: style.bodyStyle.copyWith(
              color: style.bodyStyle.color ?? style.foregroundColor,
            ),
            child: Stack(
              children: [
                Padding(
                  padding: style.contentPadding,
                  child: Theme(
                    data: host.copyWith(
                      extensions: [
                        ...host.extensions.values.where(
                          (value) => value is! ReceiptThemeData,
                        ),
                        style,
                      ],
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(color: style.foregroundColor),
                      child: child,
                    ),
                  ),
                ),
                if (style.topShade)
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 32,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x33000000), Color(0x00000000)],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
