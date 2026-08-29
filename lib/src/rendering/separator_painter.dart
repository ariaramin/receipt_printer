import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../theme/receipt_theme_data.dart';

class SeparatorPainter extends CustomPainter {
  const SeparatorPainter(this.color, this.thickness, this.style);
  final Color color;
  final double thickness;
  final ReceiptDividerStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness;
    if (style == ReceiptDividerStyle.solid) {
      canvas.drawLine(
        Offset(0, size.height / 2),
        Offset(size.width, size.height / 2),
        paint,
      );
      return;
    }
    final dash = style == ReceiptDividerStyle.dotted
        ? thickness
        : thickness * 4;
    for (double x = 0; x < size.width; x += dash + thickness * 3) {
      if (style == ReceiptDividerStyle.dotted) {
        canvas.drawCircle(
          Offset(x + thickness / 2, size.height / 2),
          thickness / 2,
          paint,
        );
      } else {
        canvas.drawLine(
          Offset(x, size.height / 2),
          Offset(math.min(x + dash, size.width), size.height / 2),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(SeparatorPainter oldDelegate) =>
      color != oldDelegate.color ||
      thickness != oldDelegate.thickness ||
      style != oldDelegate.style;
}
