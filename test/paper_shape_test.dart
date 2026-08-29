import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';
import 'package:receipt_printer/src/rendering/paper_edge.dart';

void main() {
  test(
    'paper cuts stay inside bounds, are stable, and reclip on shape changes',
    () {
      for (final shape in ReceiptPaperShape.values) {
        final clipper = PaperEdge(12, 14, BorderRadius.zero, shape);
        for (final size in [
          const Size(320, 400),
          const Size(3, 2),
          Size.zero,
        ]) {
          final path = clipper.getClip(size);
          final bounds = path.getBounds();
          expect(bounds.left, greaterThanOrEqualTo(0));
          expect(bounds.top, greaterThanOrEqualTo(0));
          expect(bounds.right, lessThanOrEqualTo(size.width));
          expect(bounds.bottom, lessThanOrEqualTo(size.height));
          expect(path.getBounds(), clipper.getClip(size).getBounds());
        }
        expect(clipper.shouldReclip(clipper), isFalse);
        expect(
          clipper.shouldReclip(
            const PaperEdge(
              12,
              14,
              BorderRadius.zero,
              ReceiptPaperShape.straight,
            ),
          ),
          shape != ReceiptPaperShape.straight,
        );
        final path = clipper.getClip(const Size(320, 400));
        expect(path.contains(const Offset(160, 200)), isTrue);
        expect(
          path.contains(const Offset(1, 200)),
          shape != ReceiptPaperShape.ticket,
        );
        final flat = PaperEdge(
          0,
          14,
          BorderRadius.zero,
          shape,
        ).getClip(const Size(320, 400));
        expect(flat.contains(const Offset(1, 399)), isTrue);
      }
    },
  );
}
