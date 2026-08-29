import 'package:flutter/material.dart';

import '../models/receipt_printer_stage.dart';
import '../theme/receipt_printer_style.dart';
import 'receipt_printer_status.dart';

class ReceiptMachinePanel extends StatelessWidget {
  const ReceiptMachinePanel({
    required this.stage,
    required this.labels,
    required this.style,
    this.panel,
    this.panelBuilder,
    this.screen,
    this.screenBuilder,
    this.trailing,
    super.key,
  });
  final ReceiptPrinterStage stage;
  final ReceiptPrinterLabels labels;
  final ReceiptPrinterStyle style;
  final Widget? panel;
  final Widget Function(BuildContext context, ReceiptPrinterStage stage)?
  panelBuilder;
  final Widget? screen;
  final Widget Function(BuildContext context, ReceiptPrinterStage stage)?
  screenBuilder;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    if (panel != null) return panel!;
    if (panelBuilder != null) return panelBuilder!(context, stage);

    final showStatusRow =
        (style.showStatusIndicator || style.showStatusText) || trailing != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (style.brand.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              style.brand,
              style: TextStyle(
                fontFamily: style.fontFamily,
                color: style.statusTextColor,
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
          ),
        if (showStatusRow)
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: style.headerMinHeight),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (style.showStatusIndicator || style.showStatusText)
                  Expanded(
                    child: ReceiptPrinterStatus(
                      stage: stage,
                      label: labels.forStage(stage),
                      style: style,
                    ),
                  ),
                if (trailing != null) Flexible(child: trailing!),
              ],
            ),
          ),
        if (style.showScreen)
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: style.screenMinHeight),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: style.screenColor,
                borderRadius: BorderRadius.circular(style.screenRadius),
                border: Border.all(color: const Color(0x99000000)),
              ),
              child: Padding(
                padding: style.screenPadding,
                child: DefaultTextStyle(
                  style: style.screenTextStyle.copyWith(
                    inherit: false,
                    fontFamily:
                        style.screenTextStyle.fontFamily ??
                        style.fontFamily ??
                        'monospace',
                    color: style.screenTextStyle.color ?? style.screenTextColor,
                  ),
                  child: screenBuilder != null
                      ? screenBuilder!(context, stage)
                      : (screen ?? Text(labels.forStage(stage))),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
