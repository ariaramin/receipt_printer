import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Bounded PNG export of an already-painted, complete static receipt.
abstract final class ReceiptRenderer {
  /// Captures the [RepaintBoundary] identified by [boundaryKey].
  ///
  /// Call after the frame paints and after images/fonts finish loading. Use a
  /// static ReceiptView, not a lazy viewport (which captures only visible rows).
  /// No filesystem, PDF, device transport or hidden offscreen tree is created.
  /// The pixel ceiling bounds the raw RGBA buffer, not total codec memory.
  static Future<Uint8List> capturePng(
    GlobalKey boundaryKey, {
    double pixelRatio = 2,
    int maxPixels = 16000000,
  }) async {
    if (!pixelRatio.isFinite || pixelRatio <= 0 || maxPixels <= 0) {
      throw ArgumentError(
        'pixelRatio and maxPixels must be positive and finite',
      );
    }
    final render = boundaryKey.currentContext?.findRenderObject();
    if (render is! RenderRepaintBoundary ||
        !render.hasSize ||
        !render.attached) {
      throw StateError(
        'The key must identify a mounted, painted RepaintBoundary',
      );
    }
    assert(() {
      if (render.debugNeedsPaint) {
        throw StateError('Wait until the receipt has painted');
      }
      return true;
    }());
    final width = render.size.width * pixelRatio;
    final height = render.size.height * pixelRatio;
    if (!width.isFinite ||
        !height.isFinite ||
        width <= 0 ||
        height <= 0 ||
        width > 16384 ||
        height > 16384 ||
        width.ceil() * height.ceil() > maxPixels) {
      throw ArgumentError(
        'Capture exceeds the pixel/dimension budget; reduce pixelRatio or paginate',
      );
    }
    final image = await render.toImage(pixelRatio: pixelRatio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) {
        throw StateError('The engine could not encode this receipt');
      }
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } finally {
      image.dispose();
    }
  }
}
