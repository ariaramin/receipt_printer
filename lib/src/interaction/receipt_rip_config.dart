import 'package:flutter/material.dart';

import '../theme/receipt_paper_style.dart';

/// Physical pull axis, independent of text direction.
enum ReceiptRipDirection {
  down,
  up,
  left,
  right,
  all,
  any;

  /// Whether pull can occur in any / full direction.
  bool get isOmnidirectional => this == all || this == any;
}

/// Observable interaction lifecycle. Armed is emitted before ripping begins.
enum ReceiptRipState { idle, pulling, armed, ripping, detached, resetting }

/// The connection guide, separate from the eventual torn contour.
enum ReceiptRipLineStyle { hidden, perforated, dashed, serrated, guide, torn }

/// Logical-pixel gesture region. Outside this region, scrolling stays available.
@immutable
class ReceiptGrabArea {
  /// The complete sheet accepts dragging.
  const ReceiptGrabArea.entire()
    : height = null,
      width = null,
      alignment = Alignment.center;

  /// A wide lower strip; recommended for long, externally scrolled receipts.
  const ReceiptGrabArea.bottom({this.height = 80})
    : width = null,
      alignment = Alignment.bottomCenter;

  /// A wide upper strip.
  const ReceiptGrabArea.top({this.height = 80})
    : width = null,
      alignment = Alignment.topCenter;

  /// A left strip for horizontal swipe/pull gestures.
  const ReceiptGrabArea.left({this.width = 80})
    : height = null,
      alignment = Alignment.centerLeft;

  /// A right strip for horizontal swipe/pull gestures.
  const ReceiptGrabArea.right({this.width = 80})
    : height = null,
      alignment = Alignment.centerRight;

  /// A smaller, discoverable lower handle.
  const ReceiptGrabArea.handle({this.height = 48, this.width = 160})
    : alignment = Alignment.bottomCenter;

  /// A custom logical region, clamped to the sheet's layout bounds.
  const ReceiptGrabArea.custom({
    required this.height,
    required this.width,
    this.alignment = Alignment.center,
  });

  /// Null fills the available dimension. Non-null dimensions must be >=48.
  final double? height, width;

  /// Physical alignment within the sheet.
  final Alignment alignment;

  static const presets = <String, ReceiptGrabArea>{
    'entire': ReceiptGrabArea.entire(),
    'bottom': ReceiptGrabArea.bottom(),
    'top': ReceiptGrabArea.top(),
    'left': ReceiptGrabArea.left(),
    'right': ReceiptGrabArea.right(),
    'handle': ReceiptGrabArea.handle(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptGrabArea &&
          runtimeType == other.runtimeType &&
          height == other.height &&
          width == other.width &&
          alignment == other.alignment;

  @override
  int get hashCode => Object.hash(height, width, alignment);
}

/// Pull resistance and short detached motion; all distances are logical pixels.
@immutable
class ReceiptRipPhysics {
  const ReceiptRipPhysics({
    this.threshold = 96,
    this.resistance = .65,
    this.maxPull = 140,
    this.spring = 280,
    this.damping = 28,
    this.flingVelocity = 900,
    this.velocityMultiplier = .16,
    this.gravity = 320,
    this.rotation = .055,
    this.detachDistance = 54,
    this.duration = const Duration(milliseconds: 380),
  }) : assert(threshold >= 32 && threshold <= 400),
       assert(resistance >= .1 && resistance <= 1.5),
       assert(maxPull >= 48 && maxPull <= 600),
       assert(spring >= 50 && spring <= 1000),
       assert(damping >= 5 && damping <= 100),
       assert(flingVelocity >= 200 && flingVelocity <= 4000),
       assert(velocityMultiplier >= 0 && velocityMultiplier <= 1),
       assert(gravity >= 0 && gravity <= 2000),
       assert(rotation >= 0 && rotation <= .4),
       assert(detachDistance >= 0 && detachDistance <= 300);

  final double threshold,
      resistance,
      maxPull,
      spring,
      damping,
      flingVelocity,
      velocityMultiplier,
      gravity,
      rotation,
      detachDistance;
  final Duration duration;

  ReceiptRipPhysics copyWith({
    double? threshold,
    double? resistance,
    double? maxPull,
    double? spring,
    double? damping,
    double? flingVelocity,
    double? velocityMultiplier,
    double? gravity,
    double? rotation,
    double? detachDistance,
    Duration? duration,
  }) => ReceiptRipPhysics(
    threshold: threshold ?? this.threshold,
    resistance: resistance ?? this.resistance,
    maxPull: maxPull ?? this.maxPull,
    spring: spring ?? this.spring,
    damping: damping ?? this.damping,
    flingVelocity: flingVelocity ?? this.flingVelocity,
    velocityMultiplier: velocityMultiplier ?? this.velocityMultiplier,
    gravity: gravity ?? this.gravity,
    rotation: rotation ?? this.rotation,
    detachDistance: detachDistance ?? this.detachDistance,
    duration: duration ?? this.duration,
  );
}

/// Opt-in paper interaction. No data, payment or transport operation is performed.
@immutable
class ReceiptRipConfig {
  const ReceiptRipConfig({
    this.enabled = false,
    this.direction = ReceiptRipDirection.down,
    this.physics = const ReceiptRipPhysics(),
    this.fling = true,
    this.grabArea = const ReceiptGrabArea.bottom(),
    this.showHint = true,
    this.haptics = false,
    this.thresholdHaptic = true,
    this.tearHaptic = true,
    this.autoReset = false,
    this.resetDelay = const Duration(seconds: 2),
    this.reduceMotion = false,
    this.lineStyle = ReceiptRipLineStyle.perforated,
    this.lineColor = const Color(0xff77766f),
    this.lineThickness = 1,
    this.dash = 3,
    this.gap = 3,
    this.tearOffset = 0,
    this.tearEdge = const ReceiptPaperEdge(
      shape: ReceiptPaperEdgeShape.roughTorn,
      depth: 6,
    ),
    this.paperColor = const Color(0xfffffcf5),
    this.hint = 'Pull to tear',
    this.tearLabel = 'Tear receipt',
    this.resetLabel = 'Reset receipt',
  });

  /// Disabled by default; enable only after a printed sheet is ready.
  final bool enabled;
  final ReceiptRipDirection direction;
  final ReceiptRipPhysics physics;

  /// A forward fling can tear after at least 15% of threshold travel.
  final bool fling;
  final ReceiptGrabArea grabArea;

  /// Hidden after the first gesture, until the capture host is replaced.
  final bool showHint;

  /// Haptics are optional and unsupported platforms are ignored.
  final bool haptics, thresholdHaptic, tearHaptic;

  /// Automatically returns the detached sheet after [resetDelay].
  final bool autoReset;
  final Duration resetDelay;

  /// Adds reduced motion to the platform preference; cannot override it off.
  final bool reduceMotion;
  final ReceiptRipLineStyle lineStyle;
  final Color lineColor;
  final double lineThickness, dash, gap, tearOffset;
  final ReceiptPaperEdge tearEdge;
  final Color paperColor;
  final String hint, tearLabel, resetLabel;

  ReceiptRipConfig copyWith({
    bool? enabled,
    ReceiptRipDirection? direction,
    ReceiptRipPhysics? physics,
    bool? fling,
    ReceiptGrabArea? grabArea,
    bool? showHint,
    bool? haptics,
    bool? thresholdHaptic,
    bool? tearHaptic,
    bool? autoReset,
    Duration? resetDelay,
    bool? reduceMotion,
    ReceiptRipLineStyle? lineStyle,
    Color? lineColor,
    double? lineThickness,
    double? dash,
    double? gap,
    double? tearOffset,
    ReceiptPaperEdge? tearEdge,
    Color? paperColor,
    String? hint,
    String? tearLabel,
    String? resetLabel,
  }) => ReceiptRipConfig(
    enabled: enabled ?? this.enabled,
    direction: direction ?? this.direction,
    physics: physics ?? this.physics,
    fling: fling ?? this.fling,
    grabArea: grabArea ?? this.grabArea,
    showHint: showHint ?? this.showHint,
    haptics: haptics ?? this.haptics,
    thresholdHaptic: thresholdHaptic ?? this.thresholdHaptic,
    tearHaptic: tearHaptic ?? this.tearHaptic,
    autoReset: autoReset ?? this.autoReset,
    resetDelay: resetDelay ?? this.resetDelay,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    lineStyle: lineStyle ?? this.lineStyle,
    lineColor: lineColor ?? this.lineColor,
    lineThickness: lineThickness ?? this.lineThickness,
    dash: dash ?? this.dash,
    gap: gap ?? this.gap,
    tearOffset: tearOffset ?? this.tearOffset,
    tearEdge: tearEdge ?? this.tearEdge,
    paperColor: paperColor ?? this.paperColor,
    hint: hint ?? this.hint,
    tearLabel: tearLabel ?? this.tearLabel,
    resetLabel: resetLabel ?? this.resetLabel,
  );

  static const presets = <String, ReceiptRipConfig>{
    'natural': ReceiptRipConfig(enabled: true),
    'soft': ReceiptRipConfig(
      enabled: true,
      physics: ReceiptRipPhysics(resistance: .9, spring: 180, damping: 24),
    ),
    'snappy': ReceiptRipConfig(
      enabled: true,
      physics: ReceiptRipPhysics(
        threshold: 72,
        maxPull: 100,
        spring: 420,
        damping: 34,
        duration: Duration(milliseconds: 260),
      ),
    ),
    'playful': ReceiptRipConfig(
      enabled: true,
      physics: ReceiptRipPhysics(
        threshold: 120,
        maxPull: 180,
        spring: 220,
        damping: 18,
        gravity: 480,
        rotation: .12,
      ),
    ),
    'minimal': ReceiptRipConfig(
      enabled: true,
      physics: ReceiptRipPhysics(
        threshold: 48,
        maxPull: 64,
        spring: 500,
        damping: 40,
        detachDistance: 24,
        rotation: .02,
        duration: Duration(milliseconds: 200),
      ),
      lineStyle: ReceiptRipLineStyle.hidden,
      showHint: false,
    ),
  };
}

/// Host application callbacks.
@immutable
class ReceiptRipCallbacks {
  const ReceiptRipCallbacks({
    this.onStart,
    this.onProgress,
    this.onThresholdReached,
    this.onTear,
    this.onRipped,
    this.onCancelled,
    this.onStateChanged,
  });

  /// The first user drag or programmatic tear command.
  final VoidCallback? onStart;

  /// Drag travel towards the threshold, normalized to 0.0..1.0.
  final ValueChanged<double>? onProgress;

  /// The user pulled past [ReceiptRipPhysics.threshold].
  final VoidCallback? onThresholdReached;

  /// Separation has begun; audio or celebration should start now.
  final VoidCallback? onTear;

  /// Detached motion finished and the receipt is stationary.
  final VoidCallback? onRipped;

  /// The user released before the threshold and the receipt is springing back.
  final VoidCallback? onCancelled;

  /// All lifecycle states.
  final ValueChanged<ReceiptRipState>? onStateChanged;
}
