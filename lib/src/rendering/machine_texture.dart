import 'package:flutter/rendering.dart';

class MachineTexture extends CustomPainter {
  const MachineTexture(this.radius);
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
    );
    final ink = Paint()..color = const Color(0x08ffffff);
    for (double y = 2; y < size.height; y += 4) {
      for (double x = 2; x < size.width; x += 4) {
        canvas.drawCircle(Offset(x, y), .65, ink);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MachineTexture oldDelegate) =>
      oldDelegate.radius != radius;
}
