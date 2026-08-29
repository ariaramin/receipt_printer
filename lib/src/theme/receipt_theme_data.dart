import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// The appearance of a receipt rule.
enum ReceiptDividerStyle { solid, dashed, dotted }

/// Paper silhouette. Edge depth/count are controlled by the theme's tooth tokens.
enum ReceiptPaperShape { serrated, straight, scalloped, torn, ticket }

/// Central paper tokens, installed in [ThemeData.extensions] or on a view.
@immutable
class ReceiptThemeData extends ThemeExtension<ReceiptThemeData> {
  /// Warm, monospaced paper defaults inspired by the reference proportions.
  const ReceiptThemeData({
    this.width = 320,
    this.backgroundColor = const Color(0xfffffdf7),
    this.foregroundColor = const Color(0xff282722),
    this.dividerColor = const Color(0xffaaa69d),
    this.contentPadding = const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 40),
    this.itemSpacing = 12,
    this.sectionSpacing = 16,
    this.dividerThickness = 1,
    this.dividerStyle = ReceiptDividerStyle.dashed,
    this.bodyStyle = const TextStyle(
      fontFamily: 'monospace',
      fontSize: 12,
      height: 1.5,
    ),
    this.titleStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
    ),
    this.sectionTitleStyle,
    this.totalStyle = const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w800,
    ),
    this.footerStyle = const TextStyle(fontSize: 10),
    this.headerAlignment = TextAlign.center,
    this.footerAlignment = TextAlign.center,
    this.amountTextDirection,
    this.border = const Border(),
    this.borderRadius = BorderRadius.zero,
    this.shadows = const [],
    this.toothDepth = 5,
    this.teeth = 40,
    this.paperShape = ReceiptPaperShape.serrated,
    this.topShade = false,
  }) : assert(width > 0 && width < double.infinity),
       assert(itemSpacing >= 0 && sectionSpacing >= 0),
       assert(dividerThickness > 0),
       assert(toothDepth >= 0 && toothDepth < double.infinity),
       assert(teeth > 0);

  /// Resolves global tokens, keeping paper light even in a dark host app.
  static ReceiptThemeData of(BuildContext context) =>
      Theme.of(context).extension<ReceiptThemeData>() ??
      (Theme.of(context).brightness == Brightness.dark
          ? const ReceiptThemeData(backgroundColor: Color(0xfff4f0e7))
          : const ReceiptThemeData());

  /// Maximum paper width in logical pixels, not millimeters.
  final double width;

  /// Paper fill.
  final Color backgroundColor;

  /// Default ink color.
  final Color foregroundColor;

  /// Separator ink.
  final Color dividerColor;

  /// Direction-aware content inset.
  final EdgeInsetsGeometry contentPadding;

  /// Vertical gap between rows.
  final double itemSpacing;

  /// Vertical gap around sections.
  final double sectionSpacing;

  /// Stroke thickness of normal separators.
  final double dividerThickness;

  /// Normal separator pattern.
  final ReceiptDividerStyle dividerStyle;

  /// Base type including application-supplied font family/fallbacks.
  final TextStyle bodyStyle;

  /// Heading style merged with the base type.
  final TextStyle titleStyle;

  /// Optional section heading style; null inherits the document title style.
  final TextStyle? sectionTitleStyle;

  /// Emphasized-total style merged with the base type.
  final TextStyle totalStyle;

  /// Closing message style merged with the base type.
  final TextStyle footerStyle;

  /// Merchant text alignment.
  final TextAlign headerAlignment;

  /// Closing message alignment.
  final TextAlign footerAlignment;

  /// Optional bidi base direction for amounts; null inherits receipt direction.
  final TextDirection? amountTextDirection;

  /// Optional paper border.
  final BoxBorder border;

  /// Corner shape, intersected with the selected paper silhouette.
  final BorderRadius borderRadius;

  /// Outer paper shadows. Treat the list as immutable.
  final List<BoxShadow> shadows;

  /// Cut depth; zero produces a flat edge. For tickets, the side-notch radius.
  final double toothDepth;

  /// Number of teeth, scallops or torn segments. Ignored for straight/ticket.
  final int teeth;

  /// Bottom cut, or a flat ticket with semicircular side notches at mid-height.
  final ReceiptPaperShape paperShape;

  /// Whether to draw the feed-slot shadow across the top.
  final bool topShade;

  @override
  ReceiptThemeData copyWith({
    double? width,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? dividerColor,
    EdgeInsetsGeometry? contentPadding,
    double? itemSpacing,
    double? sectionSpacing,
    double? dividerThickness,
    ReceiptDividerStyle? dividerStyle,
    TextStyle? bodyStyle,
    TextStyle? titleStyle,
    TextStyle? sectionTitleStyle,
    TextStyle? totalStyle,
    TextStyle? footerStyle,
    TextAlign? headerAlignment,
    TextAlign? footerAlignment,
    TextDirection? amountTextDirection,
    bool clearAmountDirection = false,
    BoxBorder? border,
    BorderRadius? borderRadius,
    List<BoxShadow>? shadows,
    double? toothDepth,
    int? teeth,
    ReceiptPaperShape? paperShape,
    bool? topShade,
  }) => ReceiptThemeData(
    width: width ?? this.width,
    backgroundColor: backgroundColor ?? this.backgroundColor,
    foregroundColor: foregroundColor ?? this.foregroundColor,
    dividerColor: dividerColor ?? this.dividerColor,
    contentPadding: contentPadding ?? this.contentPadding,
    itemSpacing: itemSpacing ?? this.itemSpacing,
    sectionSpacing: sectionSpacing ?? this.sectionSpacing,
    dividerThickness: dividerThickness ?? this.dividerThickness,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    bodyStyle: bodyStyle ?? this.bodyStyle,
    titleStyle: titleStyle ?? this.titleStyle,
    sectionTitleStyle: sectionTitleStyle ?? this.sectionTitleStyle,
    totalStyle: totalStyle ?? this.totalStyle,
    footerStyle: footerStyle ?? this.footerStyle,
    headerAlignment: headerAlignment ?? this.headerAlignment,
    footerAlignment: footerAlignment ?? this.footerAlignment,
    amountTextDirection: clearAmountDirection
        ? null
        : amountTextDirection ?? this.amountTextDirection,
    border: border ?? this.border,
    borderRadius: borderRadius ?? this.borderRadius,
    shadows: shadows == null ? this.shadows : List.unmodifiable(shadows),
    toothDepth: toothDepth ?? this.toothDepth,
    teeth: teeth ?? this.teeth,
    paperShape: paperShape ?? this.paperShape,
    topShade: topShade ?? this.topShade,
  );

  @override
  ReceiptThemeData lerp(covariant ReceiptThemeData? other, double t) {
    if (other == null) {
      return this;
    }
    final discrete = t < .5 ? this : other;
    return discrete.copyWith(
      width: lerpDouble(width, other.width, t),
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t),
      foregroundColor: Color.lerp(foregroundColor, other.foregroundColor, t),
      dividerColor: Color.lerp(dividerColor, other.dividerColor, t),
      contentPadding: EdgeInsetsGeometry.lerp(
        contentPadding,
        other.contentPadding,
        t,
      ),
      itemSpacing: lerpDouble(itemSpacing, other.itemSpacing, t),
      sectionSpacing: lerpDouble(sectionSpacing, other.sectionSpacing, t),
      dividerThickness: lerpDouble(dividerThickness, other.dividerThickness, t),
      bodyStyle: TextStyle.lerp(bodyStyle, other.bodyStyle, t),
      titleStyle: TextStyle.lerp(titleStyle, other.titleStyle, t),
      sectionTitleStyle: TextStyle.lerp(
        sectionTitleStyle,
        other.sectionTitleStyle,
        t,
      ),
      totalStyle: TextStyle.lerp(totalStyle, other.totalStyle, t),
      footerStyle: TextStyle.lerp(footerStyle, other.footerStyle, t),
      border: BoxBorder.lerp(border, other.border, t),
      borderRadius: BorderRadius.lerp(borderRadius, other.borderRadius, t),
      shadows: BoxShadow.lerpList(shadows, other.shadows, t),
      toothDepth: lerpDouble(toothDepth, other.toothDepth, t),
    );
  }
}
