import 'package:flutter/material.dart';

import '../models/receipt_printer_stage.dart';
import '../controller/receipt_printer_controller.dart';
import '../theme/receipt_printer_style.dart';
import '../theme/receipt_printer_preset.dart';
import '../theme/receipt_paper_style.dart';
import '../theme/receipt_preset_scope.dart';
import '../theme/receipt_theme_data.dart';
import 'receipt_feed.dart';
import 'receipt_machine.dart';
import '../interaction/receipt_rip_config.dart';
import '../interaction/receipt_audio_config.dart';
import '../interaction/receipt_audio_host.dart';
import '../interaction/receipt_confetti_config.dart';
import '../interaction/receipt_tear_scope.dart';
import '../rendering/printer_column.dart';

/// An animated checkout visualization, not a payment operation or printer driver.
class ReceiptPrinter extends StatelessWidget {
  /// Use a static paper child, or a lazy ReceiptView with [outputHeight].
  ///
  /// Stages are parent-owned. Printing does not automatically become complete.
  /// Change the stage away from printing and back (or change key) to replay.
  const ReceiptPrinter({
    required this.child,
    this.stage = ReceiptPrinterStage.complete,
    this._labels,
    this._style,
    this.preset,
    this.paper,
    this.receiptTheme,
    this.panel,
    this.panelBuilder,
    this.screen,
    this.screenBuilder,
    this.trailing,
    this.textDirection,
    this.outputHeight,
    this.controller,
    this._interaction,
    this._confetti,
    this.ripCallbacks = const ReceiptRipCallbacks(),
    this.audio = const ReceiptAudioConfig(),
    super.key,
  }) : assert(
         outputHeight == null ||
             (outputHeight > 0 && outputHeight < double.infinity),
       );

  /// Natural paper content for full receipt capture. The legacy
  /// ReceiptView.scrollable with [outputHeight] opts into a lazy viewport.
  final Widget child;

  /// Optional capture handle. Captures this child separately from the shell.
  final ReceiptPrinterController? controller;

  /// Optional tactile pull-to-rip behavior, disabled by default.
  final ReceiptRipConfig? _interaction;
  ReceiptRipConfig get interaction =>
      _interaction ?? preset?.rip ?? const ReceiptRipConfig();

  /// Optional vector celebration, excluded from all PNG exports.
  final ReceiptConfettiConfig? _confetti;
  ReceiptConfettiConfig get confetti =>
      _confetti ?? preset?.confetti ?? const ReceiptConfettiConfig();

  /// Lifecycle hooks; callers may attach sound or application behavior.
  final ReceiptRipCallbacks ripCallbacks;

  /// Optional synchronized audio; silent by default.
  final ReceiptAudioConfig audio;

  /// Finite paper viewport height, including paper padding, excluding the shell.
  ///
  /// Null preserves natural document height. A bounded output feeds the viewport,
  /// not the full document; child scrolling stays independent of feed animation.
  /// Use a lazy child for long documents; this does not virtualize a static child.
  final double? outputHeight;

  /// Current visual stage; no timers or payment requests are started.
  final ReceiptPrinterStage stage;

  /// Localized machine messages.
  final ReceiptPrinterLabels? _labels;
  ReceiptPrinterLabels get labels =>
      _labels ??
      (preset == null
          ? const ReceiptPrinterLabels()
          : const ReceiptPrinterLabels(
              processing: 'Preparing',
              printing: 'Printing',
              complete: 'Ready to print',
            ));

  /// Machine appearance and feed duration.
  final ReceiptPrinterStyle? _style;
  ReceiptPrinterStyle get style =>
      _style ?? preset?.shell ?? const ReceiptPrinterStyle();

  /// A shared shell, paper, receipt theme and interaction default.
  final ReceiptPrinterPreset? preset;

  /// Override using preset.paper.copyWith to preserve other paper defaults.
  final ReceiptPaperStyle? paper;

  /// Override using preset.theme.copyWith to preserve receipt typography.
  final ReceiptThemeData? receiptTheme;

  /// Optional custom panel replacing default machine panel layout.
  final Widget? panel;

  /// Optional builder function for dynamic panel content based on [stage].
  final Widget Function(BuildContext context, ReceiptPrinterStage stage)?
  panelBuilder;

  /// Optional screen content inside the LCD display.
  final Widget? screen;

  /// Optional builder function for dynamic screen content based on [stage].
  final Widget Function(BuildContext context, ReceiptPrinterStage stage)?
  screenBuilder;

  /// Optional header accessory, such as a device identifier.
  final Widget? trailing;

  /// Document direction; null inherits from the application.
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) => ReceiptAudioHost(
    config: audio,
    builder: (tear) => _buildCapture(context, tear),
  );

  Widget _buildCapture(BuildContext context, VoidCallback tear) {
    if (controller != null || interaction.enabled || confetti.enabled) {
      return ReceiptCapture(
        controller: controller,
        interaction: interaction,
        confetti: confetti,
        ripCallbacks: ReceiptRipCallbacks(
          onStart: ripCallbacks.onStart,
          onProgress: ripCallbacks.onProgress,
          onThresholdReached: ripCallbacks.onThresholdReached,
          onTear: () {
            tear();
            ripCallbacks.onTear?.call();
          },
          onRipped: ripCallbacks.onRipped,
          onCancelled: ripCallbacks.onCancelled,
          onStateChanged: ripCallbacks.onStateChanged,
        ),
        ready: stage == ReceiptPrinterStage.complete,
        child: child,
        printerBuilder: (context, receipt) => _buildPrinter(context, receipt),
      );
    }
    return _buildPrinter(context, child);
  }

  Widget _buildPrinter(BuildContext context, Widget receipt) {
    final host = Theme.of(context);
    return Directionality(
      textDirection:
          textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr,
      child: SizedBox(
        width: style.width,
        child: PrinterColumn(
          lipStyle: preset == null ? null : style,
          detached: ReceiptTearScope.maybeOf(context)?.separated ?? false,
          children: [
            Transform.translate(
              offset: Offset(0, -style.overlap),
              child: FractionallySizedBox(
                widthFactor: style.outputWidthFactor,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: style.outputInset),
                  child: ReceiptFeed(
                    stage: stage,
                    duration: style.duration,
                    child: Theme(
                      data: host.copyWith(
                        extensions: [
                          ...host.extensions.values.where(
                            (value) => value is! ReceiptThemeData,
                          ),
                          (receiptTheme ??
                                  preset?.theme ??
                                  ReceiptThemeData.of(context))
                              .copyWith(
                                topShade:
                                    !(ReceiptTearScope.maybeOf(context)
                                            ?.separated ??
                                        false),
                              ),
                        ],
                      ),
                      child: ReceiptPresetScope(
                        paper: paper ?? preset?.paper,
                        child: SizedBox(height: outputHeight, child: receipt),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ReceiptMachine(
              stage: stage,
              labels: labels,
              style: style,
              panel: panel,
              panelBuilder: panelBuilder,
              screen: screen,
              screenBuilder: screenBuilder,
              trailing: trailing,
            ),
          ],
        ),
      ),
    );
  }
}
