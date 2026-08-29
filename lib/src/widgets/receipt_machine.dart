import 'package:flutter/material.dart';

import '../models/receipt_printer_stage.dart';
import '../rendering/machine_texture.dart';
import '../rendering/printer_housing.dart';
import '../rendering/paper_surface.dart';
import '../theme/receipt_printer_style.dart';
import 'receipt_machine_panel.dart';

class ReceiptMachine extends StatelessWidget {
  const ReceiptMachine({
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
  Widget build(BuildContext context) => CustomPaint(
    painter: PaperSurface(
      contour: PrinterHousing(style),
      color: style.machineColor,
      border: style.border,
      shadows: style.shadows,
    ),
    foregroundPainter: HousingDetails(style),
    child: ClipPath(
      clipper: PrinterHousing(style),
      child: CustomPaint(
        foregroundPainter: style.texture ? MachineTexture(style.radius) : null,
        child: Stack(
          children: [
            Padding(
              padding: style.padding,
              child: ReceiptMachinePanel(
                stage: stage,
                labels: labels,
                style: style,
                panel: panel,
                panelBuilder: panelBuilder,
                screen: screen,
                screenBuilder: screenBuilder,
                trailing: trailing,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: style.slotBottom,
              height: style.slotHeight,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: style.slotInset),
                child: ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: style.slotColor,
                      borderRadius: BorderRadius.circular(style.slotRadius),
                      border: Border(
                        top: BorderSide(color: style.slotHighlight),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x66000000),
                          blurRadius: 3,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
