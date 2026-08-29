import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/receipt_printer_style.dart';

/// Preserves flex layout/child identity while ensuring paper is painted on top of the printer shell layer.
class PrinterColumn extends MultiChildRenderObjectWidget {
  const PrinterColumn({
    this.detached = false,
    this.lipStyle,
    required super.children,
    super.key,
  });
  final bool detached;
  final ReceiptPrinterStyle? lipStyle;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _PrinterFlex(detached, lipStyle);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _PrinterFlex)
        ..detached = detached
        ..lipStyle = lipStyle;
}

class _PrinterFlex extends RenderFlex {
  _PrinterFlex(this._detached, this._lipStyle)
    : super(
        direction: Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        verticalDirection: VerticalDirection.up,
        crossAxisAlignment: CrossAxisAlignment.center,
      );

  ReceiptPrinterStyle? _lipStyle;
  set lipStyle(ReceiptPrinterStyle? value) {
    if (_lipStyle == value) return;
    _lipStyle = value;
    markNeedsPaint();
  }

  bool _detached;
  set detached(bool value) {
    if (value == _detached) return;
    _detached = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // Paint printer shell (lastChild) first, then paint paper widget (firstChild) on top.
    var child = lastChild;
    while (child != null) {
      final data = child.parentData! as FlexParentData;
      context.paintChild(child, data.offset + offset);
      child = data.previousSibling;
    }
    final style = _lipStyle;
    final shell = lastChild;
    if (!_detached && style != null && shell != null) {
      final data = shell.parentData! as FlexParentData;
      final rect = Rect.fromLTWH(
        offset.dx + data.offset.dx + style.slotInset,
        offset.dy + data.offset.dy + shell.size.height - style.overlap - 2,
        (shell.size.width - style.slotInset * 2).clamp(0, double.infinity),
        4,
      );
      context.canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        Paint()..color = style.slotColor,
      );
      context.canvas.drawLine(
        rect.topLeft,
        rect.topRight,
        Paint()
          ..color = style.slotHighlight
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    // Hit test from top to bottom: test paper widget (firstChild) first.
    var child = firstChild;
    while (child != null) {
      final target = child;
      final data = child.parentData! as FlexParentData;
      if (result.addWithPaintOffset(
        offset: data.offset,
        position: position,
        hitTest: (result, local) => target.hitTest(result, position: local),
      )) {
        return true;
      }
      child = data.nextSibling;
    }
    return false;
  }
}
