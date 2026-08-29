import 'package:flutter/material.dart';

import '../rendering/paper_contour.dart';
import '../theme/receipt_paper_style.dart';
import 'receipt_rip_config.dart';
import 'rip_engine.dart';

class TearConnectionPainter extends CustomPainter {
  TearConnectionPainter(this.engine, {this.guideOnly = false})
    : super(repaint: engine);
  final RipEngine engine;
  final bool guideOnly;
  @override
  void paint(Canvas canvas, Size size) {
    final c = engine.config;
    final depth = c.tearEdge.depth;
    final edge = PaperContour(
      c.tearEdge,
      const ReceiptPaperEdge(),
      BorderRadius.zero,
      topInset: c.tearOffset,
    ).getClip(size);
    final remnant = Path.combine(
      PathOperation.difference,
      Path()..addRect(Rect.fromLTWH(0, 0, size.width, c.tearOffset + depth)),
      edge,
    );
    if (!guideOnly && engine.separated) {
      canvas.drawPath(remnant, Paint()..color = c.paperColor);
    } else if (!guideOnly && engine.progress > 0) {
      final d = engine.offset;
      final bridge = Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width + d.dx, c.tearOffset + depth + d.dy)
        ..lineTo(d.dx, c.tearOffset + depth + d.dy)
        ..close();
      canvas.drawPath(bridge, Paint()..color = c.paperColor);
    }
    if (!guideOnly ||
        c.lineStyle == ReceiptRipLineStyle.hidden ||
        engine.separated) {
      return;
    }
    final paint = Paint()
      ..color = c.lineColor.withValues(
        alpha: c.lineColor.a * (.4 + engine.progress * .6),
      )
      ..strokeWidth = c.lineThickness
      ..style = PaintingStyle.stroke;
    final y = c.tearOffset + depth;
    if (c.lineStyle == ReceiptRipLineStyle.torn) {
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(0, 0, size.width, y + 1));
      canvas.drawPath(edge, paint);
      canvas.restore();
    } else if (c.lineStyle == ReceiptRipLineStyle.guide) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    } else {
      for (var x = 0.0; x < size.width; x += c.dash + c.gap) {
        final end = (x + c.dash).clamp(0.0, size.width);
        if (c.lineStyle == ReceiptRipLineStyle.perforated) {
          canvas.drawCircle(
            Offset(x, y),
            c.lineThickness,
            Paint()..color = paint.color,
          );
        } else if (c.lineStyle == ReceiptRipLineStyle.serrated) {
          canvas.drawPath(
            Path()
              ..moveTo(x, y)
              ..lineTo((x + end) / 2, y + 2)
              ..lineTo(end, y),
            paint,
          );
        } else {
          canvas.drawLine(Offset(x, y), Offset(end, y), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(TearConnectionPainter oldDelegate) => true;
}
