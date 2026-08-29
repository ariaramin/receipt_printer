import 'package:flutter/rendering.dart';

class StatusCheckPainter extends CustomPainter {
  const StatusCheckPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(0, size.height * .5)
      ..lineTo(size.width * .35, size.height * .8)
      ..lineTo(size.width, size.height * .15),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );
  @override
  bool shouldRepaint(StatusCheckPainter oldDelegate) =>
      oldDelegate.color != color;
}
