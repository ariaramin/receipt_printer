import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'receipt_grab_region.dart';
import 'rip_engine.dart';
import 'tear_connection_painter.dart';

class ReceiptMotionSurface extends StatelessWidget {
  const ReceiptMotionSurface({
    required this.engine,
    required this.child,
    required this.anchorKey,
    super.key,
  });
  final RipEngine engine;
  final Widget child;
  final GlobalKey anchorKey;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: engine,
    child: child,
    builder: (context, receipt) => Stack(
      key: anchorKey,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: TearConnectionPainter(engine)),
          ),
        ),
        Transform.translate(
          offset: engine.offset,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Cap lateral sweep of a 1000-row sheet; no full-height raster cache is created.
              final box = anchorKey.currentContext?.findRenderObject();
              final height = box is RenderBox && box.hasSize
                  ? box.size.height
                  : 400.0;
              final limit = math.atan(48 / math.max(1, height));
              return Transform.rotate(
                angle: engine.angle.clamp(-limit, limit),
                alignment: Alignment.topCenter,
                child: CustomPaint(
                  foregroundPainter: TearConnectionPainter(
                    engine,
                    guideOnly: true,
                  ),
                  child: receipt,
                ),
              );
            },
          ),
        ),
        if (engine.config.enabled && engine.ready)
          Positioned.fill(child: ReceiptGrabRegion(engine: engine)),
      ],
    ),
  );
}
