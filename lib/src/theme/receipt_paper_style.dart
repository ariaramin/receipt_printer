import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Content sizes naturally; fixed reserves a minimum sheet height and extends
/// on overflow. Neither mode clips content or creates a scrollable viewport.
enum ReceiptPaperHeightMode {
  /// Sizes paper dynamically based on child receipt content.
  content,

  /// Allocates a minimum fixed target height, growing if content overflows.
  fixed,
}

/// Reusable top/bottom cut patterns. Custom samples are normalized to 0–1.
enum ReceiptPaperEdgeShape {
  straight,
  softTorn,
  roughTorn,
  fineSerrated,
  largeSerrated,
  zigzag,
  smallZigzag,
  scalloped,
  wave,
  microWave,
  ticket,
  perforated,
  deckled,
  roundedCut,
  custom,
}

/// Deterministic edge geometry independent of paper colors and shadows.
@immutable
class ReceiptPaperEdge {
  /// Creates a [ReceiptPaperEdge].
  ///
  /// [frequency] controls tooth/wave repetitions across the edge.
  /// [depth] is the maximum cut height in logical pixels.
  /// [roughness] controls procedural irregularities (0.0 = uniform, 1.0 = highly irregular).
  /// [seed] is a stable procedural seed to avoid random generation during painting.
  /// [pattern] contains immutable normalized depth samples for [ReceiptPaperEdgeShape.custom].
  const ReceiptPaperEdge({
    this.shape = ReceiptPaperEdgeShape.straight,
    this.depth = 6,
    this.frequency = 32,
    this.roughness = .5,
    this.seed = 17,
    this.pattern = const [0, 1, .3, .8],
  }) : assert(depth >= 0 && depth < double.infinity),
       assert(frequency > 0 && frequency <= 512),
       assert(roughness >= 0 && roughness <= 1);

  /// Curated cuts with distinct scale and depth; shared with the Gallery.
  static const presets = <String, ReceiptPaperEdge>{
    'straight': ReceiptPaperEdge(),
    'softTorn': ReceiptPaperEdge(
      shape: ReceiptPaperEdgeShape.softTorn,
      depth: 5,
      frequency: 30,
    ),
    'fineSerrated': ReceiptPaperEdge(
      shape: ReceiptPaperEdgeShape.fineSerrated,
      depth: 3,
      frequency: 32,
    ),
    'perforated': ReceiptPaperEdge(
      shape: ReceiptPaperEdgeShape.perforated,
      depth: 4,
      frequency: 24,
    ),
    'zigzag': ReceiptPaperEdge(
      shape: ReceiptPaperEdgeShape.zigzag,
      depth: 8,
      frequency: 20,
    ),
    'ticket': ReceiptPaperEdge(shape: ReceiptPaperEdgeShape.ticket, depth: 12),
    'scalloped': ReceiptPaperEdge(
      shape: ReceiptPaperEdgeShape.scalloped,
      depth: 8,
      frequency: 12,
    ),
    'deckled': ReceiptPaperEdge(
      shape: ReceiptPaperEdgeShape.deckled,
      depth: 6,
      frequency: 42,
    ),
  };

  /// Cut family.
  final ReceiptPaperEdgeShape shape;

  /// Maximum cut depth; clamped for small sheets.
  final double depth;

  /// Number of repeats across the paper.
  final int frequency;

  /// Procedural variation, from uniform to irregular.
  final double roughness;

  /// Stable procedural seed. No random generator is used during painting.
  final int seed;

  /// Immutable normalized depth samples for [ReceiptPaperEdgeShape.custom].
  final List<double> pattern;

  /// Returns a copy of this edge with the given fields replaced.
  ReceiptPaperEdge copyWith({
    ReceiptPaperEdgeShape? shape,
    double? depth,
    int? frequency,
    double? roughness,
    int? seed,
    List<double>? pattern,
  }) => ReceiptPaperEdge(
    shape: shape ?? this.shape,
    depth: depth ?? this.depth,
    frequency: frequency ?? this.frequency,
    roughness: roughness ?? this.roughness,
    seed: seed ?? this.seed,
    pattern: pattern ?? this.pattern,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptPaperEdge &&
          runtimeType == other.runtimeType &&
          shape == other.shape &&
          depth == other.depth &&
          frequency == other.frequency &&
          roughness == other.roughness &&
          seed == other.seed &&
          listEquals(pattern, other.pattern);

  @override
  int get hashCode => Object.hash(
    shape,
    depth,
    frequency,
    roughness,
    seed,
    Object.hashAll(pattern),
  );

  @override
  String toString() =>
      'ReceiptPaperEdge(shape: $shape, depth: $depth, frequency: $frequency)';
}

/// Edge-following shadow. Blur/spread/offset use logical pixels.
@immutable
class ReceiptPaperShadowStyle {
  /// Subtle natural paper lift by default.
  const ReceiptPaperShadowStyle({
    this.enabled = true,
    this.color = Colors.black,
    this.opacity = .16,
    this.blurRadius = 14,
    this.spreadRadius = 0,
    this.offset = const Offset(0, 6),
  }) : assert(opacity >= 0 && opacity <= 1),
       assert(blurRadius >= 0 && blurRadius < double.infinity),
       assert(spreadRadius >= 0 && spreadRadius < double.infinity);

  /// Disables the effect without changing other tokens.
  final bool enabled;

  /// Base shadow color.
  final Color color;

  /// Additional alpha multiplier.
  final double opacity;

  /// Gaussian blur radius.
  final double blurRadius;

  /// Contour expansion before blur.
  final double spreadRadius;

  /// Displacement relative to paper.
  final Offset offset;

  /// Named intensity presets shared by consumers and the studio.
  static const presets = <String, ReceiptPaperShadowStyle>{
    'none': ReceiptPaperShadowStyle(enabled: false),
    'soft': ReceiptPaperShadowStyle(
      opacity: .10,
      blurRadius: 8,
      offset: Offset(0, 3),
    ),
    'natural': ReceiptPaperShadowStyle(),
    'floating': ReceiptPaperShadowStyle(
      opacity: .18,
      blurRadius: 24,
      offset: Offset(0, 14),
    ),
    'deep': ReceiptPaperShadowStyle(
      opacity: .24,
      blurRadius: 18,
      spreadRadius: 2,
      offset: Offset(0, 10),
    ),
    'dramatic': ReceiptPaperShadowStyle(
      opacity: .32,
      blurRadius: 30,
      spreadRadius: 3,
      offset: Offset(4, 18),
    ),
  };

  /// Returns a copy of this shadow style with the given fields replaced.
  ReceiptPaperShadowStyle copyWith({
    bool? enabled,
    Color? color,
    double? opacity,
    double? blurRadius,
    double? spreadRadius,
    Offset? offset,
  }) => ReceiptPaperShadowStyle(
    enabled: enabled ?? this.enabled,
    color: color ?? this.color,
    opacity: opacity ?? this.opacity,
    blurRadius: blurRadius ?? this.blurRadius,
    spreadRadius: spreadRadius ?? this.spreadRadius,
    offset: offset ?? this.offset,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptPaperShadowStyle &&
          runtimeType == other.runtimeType &&
          enabled == other.enabled &&
          color == other.color &&
          opacity == other.opacity &&
          blurRadius == other.blurRadius &&
          spreadRadius == other.spreadRadius &&
          offset == other.offset;

  @override
  int get hashCode =>
      Object.hash(enabled, color, opacity, blurRadius, spreadRadius, offset);

  @override
  String toString() =>
      'ReceiptPaperShadowStyle(enabled: $enabled, blur: $blurRadius, offset: $offset)';
}

/// Physical-sheet styling, separate from receipt typography and host viewport.
@immutable
class ReceiptPaperStyle {
  /// A fully expanded receipt with a straight top and serrated bottom.
  const ReceiptPaperStyle({
    this.heightMode = ReceiptPaperHeightMode.content,
    this.height = 500,
    this.minHeight = 0,
    this.topEdge = const ReceiptPaperEdge(),
    this.bottomEdge = const ReceiptPaperEdge(
      shape: ReceiptPaperEdgeShape.zigzag,
    ),
    this.shadow = const ReceiptPaperShadowStyle(),
    this.textureStrength = 0,
    this.textureSeed = 17,
  }) : assert(height > 0 && height < double.infinity),
       assert(minHeight >= 0 && minHeight < double.infinity),
       assert(textureStrength >= 0 && textureStrength <= 1);

  /// Natural content height or an overflow-safe fixed target.
  final ReceiptPaperHeightMode heightMode;

  /// Target sheet height in fixed mode. Long content extends the sheet.
  final double height;

  /// Minimum physical sheet height, independent of the canvas.
  final double minHeight;

  /// Top contour.
  final ReceiptPaperEdge topEdge;

  /// Bottom contour.
  final ReceiptPaperEdge bottomEdge;

  /// Paper-only shadow.
  final ReceiptPaperShadowStyle shadow;

  /// Subtle paper grain opacity, independent of printed ink.
  final double textureStrength;

  /// Stable grain seed.
  final int textureSeed;

  /// Returns a copy of this paper style with the given fields replaced.
  ReceiptPaperStyle copyWith({
    ReceiptPaperHeightMode? heightMode,
    double? height,
    double? minHeight,
    ReceiptPaperEdge? topEdge,
    ReceiptPaperEdge? bottomEdge,
    ReceiptPaperShadowStyle? shadow,
    double? textureStrength,
    int? textureSeed,
  }) => ReceiptPaperStyle(
    heightMode: heightMode ?? this.heightMode,
    height: height ?? this.height,
    minHeight: minHeight ?? this.minHeight,
    topEdge: topEdge ?? this.topEdge,
    bottomEdge: bottomEdge ?? this.bottomEdge,
    shadow: shadow ?? this.shadow,
    textureStrength: textureStrength ?? this.textureStrength,
    textureSeed: textureSeed ?? this.textureSeed,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptPaperStyle &&
          runtimeType == other.runtimeType &&
          heightMode == other.heightMode &&
          height == other.height &&
          minHeight == other.minHeight &&
          topEdge == other.topEdge &&
          bottomEdge == other.bottomEdge &&
          shadow == other.shadow &&
          textureStrength == other.textureStrength &&
          textureSeed == other.textureSeed;

  @override
  int get hashCode => Object.hash(
    heightMode,
    height,
    minHeight,
    topEdge,
    bottomEdge,
    shadow,
    textureStrength,
    textureSeed,
  );

  @override
  String toString() =>
      'ReceiptPaperStyle(heightMode: $heightMode, top: ${topEdge.shape}, bottom: ${bottomEdge.shape})';
}
