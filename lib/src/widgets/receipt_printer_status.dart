import 'package:flutter/material.dart';

import '../models/receipt_printer_stage.dart';
import '../theme/receipt_printer_style.dart';
import '../rendering/status_check_painter.dart';

class ReceiptPrinterStatus extends StatelessWidget {
  const ReceiptPrinterStatus({
    required this.stage,
    required this.label,
    required this.style,
    super.key,
  });
  final ReceiptPrinterStage stage;
  final String label;
  final ReceiptPrinterStyle style;

  @override
  Widget build(BuildContext context) {
    final showIndicator = style.showStatusIndicator;
    final showText = style.showStatusText;

    if (!showIndicator && !showText) {
      return const SizedBox.shrink();
    }

    final complete = stage == ReceiptPrinterStage.complete;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final color = switch (stage) {
      ReceiptPrinterStage.processing => style.processingColor,
      ReceiptPrinterStage.printing => style.printingColor,
      ReceiptPrinterStage.complete => style.completeColor,
    };
    return Semantics(
      liveRegion: true,
      label: label,
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showIndicator)
            Container(
              width: 16,
              height: 16,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: complete
                  ? CustomPaint(painter: StatusCheckPainter(style.screenColor))
                  : CircularProgressIndicator(
                      value: reduceMotion ? .7 : null,
                      strokeWidth: 1.5,
                      color: style.screenColor,
                    ),
            ),
          if (showIndicator && showText) const SizedBox(width: 8),
          if (showText)
            Expanded(
              child: Text(
                label,
                style: style.statusTextStyle.copyWith(
                  inherit: false,
                  color: style.statusTextStyle.color ?? style.statusTextColor,
                  fontFamily:
                      style.statusTextStyle.fontFamily ??
                      style.fontFamily ??
                      Theme.of(context).textTheme.bodySmall?.fontFamily,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
