import 'package:flutter/material.dart';

/// Visual housing geometries, not claims of physical device compatibility.
enum ReceiptPrinterShape {
  classic,
  rounded,
  compact,
  mini,
  industrial,
  square,
  soft,
  retro,
  minimal,
  kiosk,
  handheld,
  heavyDuty,
}

/// Visual and motion tokens for the printer, independent of receipt paper.
@immutable
final class ReceiptPrinterStyle {
  /// Reference-inspired proportions. Width units are logical pixels.
  const ReceiptPrinterStyle({
    this.width = 384,
    this.outputWidthFactor = .84,
    this.outputInset = 8,
    this.overlap = 16,
    this.machineColor = const Color(0xff292825),
    this.screenColor = const Color(0xff151514),
    this.screenTextColor = const Color(0xffc7e6ad),
    this.statusTextColor = const Color(0xffd6d3d1),
    this.processingColor = const Color(0xfffcd34d),
    this.printingColor = const Color(0xff7dd3fc),
    this.completeColor = const Color(0xff34d399),
    this.radius = 26,
    this.texture = true,
    this.fontFamily,
    this.duration = const Duration(milliseconds: 2400),
    this.padding = const EdgeInsets.fromLTRB(12, 12, 12, 32),
    this.border = const Border.fromBorderSide(
      BorderSide(color: Color(0x26ffffff)),
    ),
    this.shadows = const [
      BoxShadow(
        color: Color(0x80000000),
        blurRadius: 28,
        spreadRadius: -16,
        offset: Offset(0, 20),
      ),
    ],
    this.showScreen = true,
    this.screenPadding = const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 12,
    ),
    this.screenRadius = 12,
    this.screenMinHeight = 0,
    this.headerMinHeight = 40,
    this.screenTextStyle = const TextStyle(fontSize: 10, height: 1.5),
    this.statusTextStyle = const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
    ),
    this.slotColor = const Color(0xff11110f),
    this.slotHeight = 8,
    this.slotInset = 24,
    this.slotBottom = 12,
    this.shape = ReceiptPrinterShape.classic,
    this.depth = 12,
    this.accentColor = const Color(0xff8ab596),
    this.surfaceColor = const Color(0xff424640),
    this.slotRadius = 4,
    this.slotHighlight = const Color(0x55ffffff),
    this.showControls = true,
    this.showStatusIndicator = true,
    this.showStatusText = true,
    this.brand = '',
  }) : assert(width > 0 && width < double.infinity),
       assert(outputWidthFactor > 0 && outputWidthFactor <= 1),
       assert(outputInset >= 0 && outputInset < double.infinity),
       assert(overlap >= 0 && overlap < double.infinity),
       assert(radius >= 0 && radius < double.infinity),
       assert(screenRadius >= 0 && screenRadius < double.infinity),
       assert(screenMinHeight >= 0 && screenMinHeight < double.infinity),
       assert(headerMinHeight >= 0 && headerMinHeight < double.infinity),
       assert(slotHeight >= 0 && slotHeight < double.infinity),
       assert(slotInset >= 0 && slotInset < double.infinity),
       assert(slotBottom >= 0 && slotBottom < double.infinity);

  /// Low-profile, screenless desktop printer. Customize with [copyWith].
  const ReceiptPrinterStyle.compact()
    : this(
        radius: 12,
        showScreen: false,
        texture: false,
        headerMinHeight: 24,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        slotHeight: 6,
        slotBottom: 10,
        outputWidthFactor: .92,
      );

  /// Squared terminal with a taller display and a wide output slot.
  const ReceiptPrinterStyle.terminal()
    : this(
        radius: 6,
        machineColor: const Color(0xff263744),
        texture: false,
        screenColor: const Color(0xff0e222c),
        screenRadius: 4,
        screenMinHeight: 72,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 36),
        slotInset: 18,
        slotHeight: 10,
        outputWidthFactor: .90,
      );

  /// Soft, cream-colored enclosure with a pill-shaped display.
  const ReceiptPrinterStyle.rounded()
    : this(
        radius: 44,
        machineColor: const Color(0xffded9cc),
        texture: false,
        statusTextColor: const Color(0xff393a32),
        screenRadius: 24,
        screenColor: const Color(0xff333d34),
        screenTextColor: const Color(0xffe6f0cc),
        padding: const EdgeInsets.fromLTRB(28, 20, 28, 36),
        slotInset: 32,
      );

  /// Maximum machine width.
  final double width;

  /// Output-to-machine width ratio.
  final double outputWidthFactor;

  /// Extra horizontal output inset.
  final double outputInset;

  /// Paper overlap into the bottom of the machine.
  final double overlap;

  /// Machine shell color.
  final Color machineColor;

  /// Screen fill.
  final Color screenColor;

  /// Screen foreground.
  final Color screenTextColor;

  /// Status foreground.
  final Color statusTextColor;

  /// Processing indicator color.
  final Color processingColor;

  /// Printing indicator color.
  final Color printingColor;

  /// Completion indicator color.
  final Color completeColor;

  /// Machine corner radius.
  final double radius;

  /// Whether to paint the subtle stippled surface.
  final bool texture;

  /// Optional font for both status and screen; supply a Persian-capable font.
  final String? fontFamily;

  /// Feed duration; zero displays the completed feed immediately.
  final Duration duration;

  /// Shell content inset; reserve bottom space for the slot.
  final EdgeInsetsGeometry padding;

  /// Shell outline.
  final BoxBorder border;

  /// Shell shadows; treat constructor lists as immutable.
  final List<BoxShadow> shadows;

  /// Whether the screen is visible. Status announcements remain available.
  final bool showScreen;

  /// Inset around screen content, including custom screen widgets.
  final EdgeInsetsGeometry screenPadding;

  /// Screen corner radius.
  final double screenRadius;

  /// Minimum screen height including padding; grows for large/custom text.
  final double screenMinHeight;

  /// Minimum status/header height; grows with text scale and wrapping.
  final double headerMinHeight;

  /// Screen typography; explicit color/font override corresponding color tokens.
  final TextStyle screenTextStyle;

  /// Status typography; explicit color/font override corresponding color tokens.
  final TextStyle statusTextStyle;

  /// Output-slot fill.
  final Color slotColor;

  /// Output-slot thickness; zero hides the slot.
  final double slotHeight;

  /// Symmetric output-slot inset, clamped to the available shell width.
  final double slotInset;

  /// Distance from slot to shell bottom.
  final double slotBottom;

  /// Housing silhouette and structural details.
  final ReceiptPrinterShape shape;

  /// Visible lower/side housing depth in logical pixels.
  final double depth;

  /// Physical-control accent, separate from stage status colors.
  final Color accentColor;

  /// Side/front panel color.
  final Color surfaceColor;

  /// Slot corner radius.
  final double slotRadius;

  /// Upper slot edge highlight.
  final Color slotHighlight;

  /// Whether to show non-interactive physical button/vent details.
  final bool showControls;

  /// Whether to show the circular check/progress indicator icon in the header.
  final bool showStatusIndicator;

  /// Whether to show the status text label in the header.
  final bool showStatusText;

  /// Optional generic/custom brand text; no hardware certification implied.
  final String brand;

  /// Copies a preset with local overrides; shadow overrides are snapshotted.
  ReceiptPrinterStyle copyWith({
    double? width,
    double? outputWidthFactor,
    double? outputInset,
    double? overlap,
    Color? machineColor,
    Color? screenColor,
    Color? screenTextColor,
    Color? statusTextColor,
    Color? processingColor,
    Color? printingColor,
    Color? completeColor,
    double? radius,
    bool? texture,
    String? fontFamily,
    bool clearFontFamily = false,
    Duration? duration,
    EdgeInsetsGeometry? padding,
    BoxBorder? border,
    List<BoxShadow>? shadows,
    bool? showScreen,
    EdgeInsetsGeometry? screenPadding,
    double? screenRadius,
    double? screenMinHeight,
    double? headerMinHeight,
    TextStyle? screenTextStyle,
    TextStyle? statusTextStyle,
    Color? slotColor,
    double? slotHeight,
    double? slotInset,
    double? slotBottom,
    ReceiptPrinterShape? shape,
    double? depth,
    Color? accentColor,
    Color? surfaceColor,
    double? slotRadius,
    Color? slotHighlight,
    bool? showControls,
    bool? showStatusIndicator,
    bool? showStatusText,
    String? brand,
  }) => ReceiptPrinterStyle(
    width: width ?? this.width,
    outputWidthFactor: outputWidthFactor ?? this.outputWidthFactor,
    outputInset: outputInset ?? this.outputInset,
    overlap: overlap ?? this.overlap,
    machineColor: machineColor ?? this.machineColor,
    screenColor: screenColor ?? this.screenColor,
    screenTextColor: screenTextColor ?? this.screenTextColor,
    statusTextColor: statusTextColor ?? this.statusTextColor,
    processingColor: processingColor ?? this.processingColor,
    printingColor: printingColor ?? this.printingColor,
    completeColor: completeColor ?? this.completeColor,
    radius: radius ?? this.radius,
    texture: texture ?? this.texture,
    fontFamily: clearFontFamily ? null : fontFamily ?? this.fontFamily,
    duration: duration ?? this.duration,
    padding: padding ?? this.padding,
    border: border ?? this.border,
    shadows: shadows == null ? this.shadows : List.unmodifiable(shadows),
    showScreen: showScreen ?? this.showScreen,
    screenPadding: screenPadding ?? this.screenPadding,
    screenRadius: screenRadius ?? this.screenRadius,
    screenMinHeight: screenMinHeight ?? this.screenMinHeight,
    headerMinHeight: headerMinHeight ?? this.headerMinHeight,
    screenTextStyle: screenTextStyle ?? this.screenTextStyle,
    statusTextStyle: statusTextStyle ?? this.statusTextStyle,
    slotColor: slotColor ?? this.slotColor,
    slotHeight: slotHeight ?? this.slotHeight,
    slotInset: slotInset ?? this.slotInset,
    slotBottom: slotBottom ?? this.slotBottom,
    shape: shape ?? this.shape,
    depth: depth ?? this.depth,
    accentColor: accentColor ?? this.accentColor,
    surfaceColor: surfaceColor ?? this.surfaceColor,
    slotRadius: slotRadius ?? this.slotRadius,
    slotHighlight: slotHighlight ?? this.slotHighlight,
    showControls: showControls ?? this.showControls,
    showStatusIndicator: showStatusIndicator ?? this.showStatusIndicator,
    showStatusText: showStatusText ?? this.showStatusText,
    brand: brand ?? this.brand,
  );
}
