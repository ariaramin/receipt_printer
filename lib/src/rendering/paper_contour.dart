import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../theme/receipt_paper_style.dart';

/// One cached contour drives clipping, fill, border and shadow.
class PaperContour extends CustomClipper<Path> {
  PaperContour(this.top, this.bottom, this.radius, {this.topInset = 0});
  final double topInset;
  final ReceiptPaperEdge top, bottom;
  final BorderRadius radius;
  Size? _size;
  Path? _path;

  @override
  Path getClip(Size size) {
    if (_size == size && _path != null) return _path!;
    final path = Path();
    _edge(path, size, top, false);
    _edge(path, size, bottom, true);
    path.close();
    var result = radius == BorderRadius.zero
        ? path
        : Path.combine(
            PathOperation.intersect,
            path,
            Path()..addRRect(radius.toRRect(Offset.zero & size)),
          );
    if (top.shape == ReceiptPaperEdgeShape.ticket ||
        bottom.shape == ReceiptPaperEdgeShape.ticket) {
      final depth = math.min(
        math.max(top.depth, bottom.depth),
        math.min(size.width, size.height) / 4,
      );
      final holes = Path()
        ..addOval(
          Rect.fromCircle(center: Offset(0, size.height / 2), radius: depth),
        )
        ..addOval(
          Rect.fromCircle(
            center: Offset(size.width, size.height / 2),
            radius: depth,
          ),
        );
      result = Path.combine(PathOperation.difference, result, holes);
    }
    _size = size;
    return _path = result;
  }

  void _edge(Path path, Size size, ReceiptPaperEdge edge, bool bottom) {
    final depth = math.min(edge.depth, size.height / 3);
    final smooth = [
      ReceiptPaperEdgeShape.scalloped,
      ReceiptPaperEdgeShape.wave,
      ReceiptPaperEdgeShape.microWave,
      ReceiptPaperEdgeShape.roundedCut,
    ].contains(edge.shape);
    final multiplier = switch (edge.shape) {
      ReceiptPaperEdgeShape.fineSerrated ||
      ReceiptPaperEdgeShape.smallZigzag ||
      ReceiptPaperEdgeShape.microWave => 2,
      _ => 1,
    };
    final steps = edge.frequency * multiplier * (smooth ? 12 : 2);
    for (var i = 0; i <= steps; i++) {
      final fraction = i / steps;
      final phase = fraction * edge.frequency * multiplier;
      final random =
          ((i * 1103515245 + edge.seed * 12345) & 0x7fffffff) / 0x7fffffff;
      final amplitude = switch (edge.shape) {
        ReceiptPaperEdgeShape.straight || ReceiptPaperEdgeShape.ticket => 0.0,
        ReceiptPaperEdgeShape.wave || ReceiptPaperEdgeShape.microWave =>
          (1 - math.cos(phase * math.pi * 2)) / 2,
        ReceiptPaperEdgeShape.scalloped => math.sin((phase % 1) * math.pi),
        ReceiptPaperEdgeShape.roundedCut =>
          math.pow(math.sin((phase % 1) * math.pi), 4).toDouble(),
        ReceiptPaperEdgeShape.softTorn || ReceiptPaperEdgeShape.roughTorn =>
          (.25 + .75 * random) *
              (edge.roughness + (1 - edge.roughness) * (i.isEven ? .4 : .7)),
        ReceiptPaperEdgeShape.deckled =>
          (.35 + .25 * math.sin(phase) + .4 * random * edge.roughness).clamp(
            0.0,
            1.0,
          ),
        ReceiptPaperEdgeShape.perforated => i.isEven ? .15 : .65,
        ReceiptPaperEdgeShape.custom => _sample(edge.pattern, i),
        _ => i.isEven ? 0.0 : 1.0,
      };
      final scale =
          edge.shape == ReceiptPaperEdgeShape.softTorn ||
              edge.shape == ReceiptPaperEdgeShape.microWave ||
              edge.shape == ReceiptPaperEdgeShape.fineSerrated
          ? .5
          : 1.0;
      final x = (bottom ? 1 - fraction : fraction) * size.width;
      final y = bottom
          ? size.height - depth * amplitude * scale
          : (topInset + depth * amplitude * scale).clamp(0.0, size.height);
      if (!bottom && i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
  }

  double _sample(List<double> values, int index) {
    if (values.isEmpty || values.any((v) => !v.isFinite || v < 0 || v > 1)) {
      throw ArgumentError(
        'Custom edge samples must be finite values from 0 to 1.',
      );
    }
    return values[index % values.length];
  }

  @override
  bool shouldReclip(PaperContour oldClipper) =>
      top != oldClipper.top ||
      bottom != oldClipper.bottom ||
      topInset != oldClipper.topInset ||
      radius != oldClipper.radius;
}
