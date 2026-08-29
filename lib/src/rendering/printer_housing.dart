import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/receipt_printer_style.dart';

class PrinterHousing extends CustomClipper<Path> {
  PrinterHousing(this.style);
  final ReceiptPrinterStyle style;
  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height;
    final cut = math.min(20.0, w / 8);
    final path = switch (style.shape) {
      ReceiptPrinterShape.compact =>
        Path()
          ..moveTo(cut, 0)
          ..lineTo(w - cut, 0)
          ..lineTo(w, cut / 2)
          ..lineTo(w - cut / 2, h)
          ..lineTo(cut / 2, h)
          ..lineTo(0, cut / 2)
          ..close(),
      ReceiptPrinterShape.rounded =>
        Path()..addRRect(
          BorderRadius.vertical(
            top: Radius.circular(math.max(32, style.radius)),
            bottom: const Radius.circular(8),
          ).toRRect(Offset.zero & size),
        ),
      ReceiptPrinterShape.industrial || ReceiptPrinterShape.heavyDuty =>
        Path()
          ..moveTo(cut, 0)
          ..lineTo(w - cut, 0)
          ..lineTo(w, cut)
          ..lineTo(w, h - cut)
          ..lineTo(w - cut, h)
          ..lineTo(cut, h)
          ..lineTo(0, h - cut)
          ..lineTo(0, cut)
          ..close(),
      ReceiptPrinterShape.kiosk =>
        Path()
          ..moveTo(w * .08, 0)
          ..lineTo(w * .92, 0)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
      ReceiptPrinterShape.handheld || ReceiptPrinterShape.mini =>
        Path()
          ..moveTo(w * .15, 0)
          ..lineTo(w * .85, 0)
          ..quadraticBezierTo(w, 0, w, h * .4)
          ..lineTo(w * .94, h)
          ..lineTo(w * .06, h)
          ..lineTo(0, h * .4)
          ..quadraticBezierTo(0, 0, w * .15, 0)
          ..close(),
      ReceiptPrinterShape.retro =>
        Path()
          ..moveTo(cut, 0)
          ..lineTo(w - cut, 0)
          ..lineTo(w - cut, h * .3)
          ..lineTo(w, h * .3)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..lineTo(0, h * .3)
          ..lineTo(cut, h * .3)
          ..close(),
      _ =>
        Path()..addRRect(
          BorderRadius.circular(switch (style.shape) {
            ReceiptPrinterShape.square => 2,
            ReceiptPrinterShape.rounded ||
            ReceiptPrinterShape.soft => math.max(32, style.radius),
            ReceiptPrinterShape.minimal => 10,
            _ => style.radius,
          }).toRRect(Offset.zero & size),
        ),
    };
    return path;
  }

  @override
  bool shouldReclip(PrinterHousing oldClipper) => oldClipper.style != style;
}

class HousingDetails extends CustomPainter {
  HousingDetails(this.style);
  final ReceiptPrinterStyle style;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipPath(PrinterHousing(style).getClip(size));
    if (style.border.top.width > 0) {
      canvas.drawPath(
        PrinterHousing(style).getClip(size),
        Paint()
          ..color = style.border.top.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = style.border.top.width * 2,
      );
    }
    final d = style.depth.clamp(0.0, size.height / 3);
    if (style.brand.isNotEmpty) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x18ffffff), Color(0x00ffffff), Color(0x12000000)],
          ).createShader(Offset.zero & size),
      );
      canvas.drawLine(
        Offset(0, size.height - d),
        Offset(size.width, size.height - d),
        Paint()
          ..color = const Color(0x40000000)
          ..strokeWidth = 1,
      );
      if (style.showControls) {
        final button = Offset(size.width - 22, size.height - d / 2);
        canvas.drawCircle(button, 6, Paint()..color = style.slotColor);
        canvas.drawCircle(
          button.translate(0, -1),
          4,
          Paint()..color = style.surfaceColor,
        );
      }
    }
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - d, size.width, d),
      Paint()..color = style.surfaceColor.withValues(alpha: .55),
    );
    if ([
      ReceiptPrinterShape.retro,
      ReceiptPrinterShape.handheld,
      ReceiptPrinterShape.heavyDuty,
    ].contains(style.shape)) {
      final paint = Paint()
        ..color = style.surfaceColor.withValues(alpha: .65)
        ..strokeWidth = 2;
      for (var i = 0; i < 3; i++) {
        canvas.drawLine(
          Offset(4 + i * 4, size.height * .3),
          Offset(4 + i * 4, size.height - d),
          paint,
        );
        canvas.drawLine(
          Offset(size.width - 4 - i * 4, size.height * .3),
          Offset(size.width - 4 - i * 4, size.height - d),
          paint,
        );
      }
    }
    if ([
      ReceiptPrinterShape.industrial,
      ReceiptPrinterShape.heavyDuty,
      ReceiptPrinterShape.kiosk,
    ].contains(style.shape)) {
      final paint = Paint()..color = style.surfaceColor;
      canvas.drawRect(Rect.fromLTWH(0, 0, 8, size.height), paint);
      canvas.drawRect(Rect.fromLTWH(size.width - 8, 0, 8, size.height), paint);
      for (final x in [12.0, size.width - 12]) {
        for (final y in [14.0, size.height - 14]) {
          canvas.drawCircle(Offset(x, y), 2, Paint()..color = style.slotColor);
        }
      }
    }
    if (style.showControls) {
      for (var i = 0; i < 4; i++) {
        canvas.drawLine(
          Offset(size.width - 40 + i * 5, 16),
          Offset(size.width - 40 + i * 5, 24),
          Paint()
            ..color = style.surfaceColor
            ..strokeWidth = 2,
        );
      }
      canvas.drawCircle(
        Offset(18, size.height - math.max(d / 2, 7)),
        3,
        Paint()..color = style.accentColor,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(HousingDetails oldDelegate) => oldDelegate.style != style;
}
