import 'package:flutter/material.dart';

import '../theme/receipt_paper_style.dart';

class PaperSurface extends CustomPainter {
  PaperSurface({
    required this.contour,
    required this.color,
    required this.border,
    required this.shadows,
    this.paperStyle,
    this.foreground = false,
  });
  final CustomClipper<Path> contour;
  final Color color;
  final BoxBorder border;
  final List<BoxShadow> shadows;
  final ReceiptPaperStyle? paperStyle;
  final bool foreground;

  @override
  void paint(Canvas canvas, Size size) {
    final path = contour.getClip(size);
    if (foreground) {
      if (border.top.style != BorderStyle.none && border.top.width > 0) {
        canvas.save();
        canvas.clipPath(path);
        canvas.drawPath(
          path,
          Paint()
            ..color = border.top.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = border.top.width * 2,
        );
        canvas.restore();
      }
      return;
    }
    final shadow = paperStyle?.shadow;
    final effects = shadow == null
        ? shadows
        : [
            if (shadow.enabled)
              BoxShadow(
                color: shadow.color.withValues(
                  alpha: shadow.color.a * shadow.opacity,
                ),
                blurRadius: shadow.blurRadius,
                spreadRadius: shadow.spreadRadius,
                offset: shadow.offset,
              ),
          ];
    for (final effect in effects) {
      canvas.save();
      canvas.translate(effect.offset.dx, effect.offset.dy);
      final paint = effect.toPaint();
      canvas.drawPath(path, paint);
      if (effect.spreadRadius > 0) {
        canvas.drawPath(
          path,
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = effect.spreadRadius * 2,
        );
      }
      canvas.restore();
    }
    canvas.drawPath(path, Paint()..color = color);
    final grain = paperStyle?.textureStrength ?? 0;
    if (grain > 0) {
      canvas.save();
      canvas.clipPath(path);
      final paint = Paint()
        ..color = Colors.black.withValues(alpha: grain * .12);
      // ponytail: grain is capped at 4096 dots; use a tiled shader for dense large sheets.
      final count = (size.width * size.height / 80).clamp(0, 4096).toInt();
      final seed = paperStyle!.textureSeed;
      for (var i = 0; i < count; i++) {
        canvas.drawCircle(
          Offset(
            ((i * 73 + seed) % 997) / 997 * size.width,
            ((i * 193 + seed * 7) % 991) / 991 * size.height,
          ),
          .45,
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(PaperSurface oldDelegate) =>
      contour != oldDelegate.contour ||
      color != oldDelegate.color ||
      border != oldDelegate.border ||
      shadows != oldDelegate.shadows ||
      paperStyle != oldDelegate.paperStyle ||
      foreground != oldDelegate.foreground;
}
