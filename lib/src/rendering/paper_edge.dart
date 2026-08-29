import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../theme/receipt_theme_data.dart';

class PaperEdge extends CustomClipper<Path> {
  const PaperEdge(this.depth, this.teeth, this.radius, this.shape);
  final double depth;
  final int teeth;
  final BorderRadius radius;
  final ReceiptPaperShape shape;

  @override
  Path getClip(Size size) {
    final d = math.min(depth, size.height);
    final path = Path();
    if (shape == ReceiptPaperShape.straight ||
        shape == ReceiptPaperShape.ticket ||
        d == 0) {
      path.addRect(Offset.zero & size);
    } else {
      path.lineTo(size.width, 0);
      path.lineTo(size.width, size.height - d);
      final step = size.width / teeth;
      for (var i = teeth - 1; i >= 0; i--) {
        final x = step * i;
        switch (shape) {
          case ReceiptPaperShape.scalloped:
            // Two quadratic halves keep the lobe inside the requested depth.
            path.quadraticBezierTo(
              x + step,
              size.height,
              x + step / 2,
              size.height,
            );
            path.quadraticBezierTo(x, size.height, x, size.height - d);
          case ReceiptPaperShape.torn:
            // Deterministic irregular cuts: resizing/repainting never flickers.
            final fraction = .25 + ((i * 17 + 11) % 23) / 30;
            path.lineTo(x + step * .6, size.height - d * (1 - fraction));
            path.lineTo(x, size.height - d * (.4 + (i % 3) * .2));
          case ReceiptPaperShape.serrated:
            path.lineTo(x + step / 2, size.height);
            path.lineTo(x, size.height - d);
          case ReceiptPaperShape.straight:
          case ReceiptPaperShape.ticket:
            break;
        }
      }
      path.close();
    }
    var clipped = radius == BorderRadius.zero
        ? path
        : Path.combine(
            PathOperation.intersect,
            path,
            Path()..addRRect(radius.toRRect(Offset.zero & size)),
          );
    if (shape == ReceiptPaperShape.ticket && d > 0) {
      final notch = math.min(d, math.min(size.width, size.height) / 2);
      clipped = Path.combine(
        PathOperation.difference,
        clipped,
        Path()
          ..addOval(
            Rect.fromCircle(center: Offset(0, size.height / 2), radius: notch),
          )
          ..addOval(
            Rect.fromCircle(
              center: Offset(size.width, size.height / 2),
              radius: notch,
            ),
          ),
      );
    }
    return clipped;
  }

  @override
  bool shouldReclip(PaperEdge oldClipper) =>
      oldClipper.depth != depth ||
      oldClipper.teeth != teeth ||
      oldClipper.radius != radius ||
      oldClipper.shape != shape;
}
