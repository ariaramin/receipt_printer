import 'package:flutter/material.dart';

/// Automatic event selection. An explicit controller celebration is always manual.
enum ReceiptConfettiTrigger {
  onRip,
  onPrinted,
  onCapture,
  onCodeCopied,
  manual,
}

/// Origins are relative to the paper, not the application window.
enum ReceiptConfettiOrigin { slot, tearPoint, center, custom }

/// Bounded vector celebration. Never included in receipt or printer PNG capture.
@immutable
class ReceiptConfettiConfig {
  const ReceiptConfettiConfig({
    this.enabled = false,
    this.trigger = ReceiptConfettiTrigger.onRip,
    this.particleCount = 36,
    this.duration = const Duration(milliseconds: 1000),
    this.gravity = 360,
    this.spread = .8,
    this.launchVelocity = 200,
    this.particleSize = 5,
    this.opacity = .9,
    this.rotation = 6,
    this.fade = true,
    this.origin = ReceiptConfettiOrigin.tearPoint,
    this.alignment = Alignment.topCenter,
    this.offset = Offset.zero,
    this.direction = -1.5707963267948966,
    this.seed = 17,
    this.colors = const [
      Color(0xff28785c),
      Color(0xffecb84c),
      Color(0xffd98391),
    ],
  });
  final bool enabled;
  final ReceiptConfettiTrigger trigger;

  /// 0–160 particles; bursts replace the previous burst instead of accumulating.
  final int particleCount;

  /// 100–3000 ms, independent of frame rate.
  final Duration duration;

  /// Logical pixels/second squared, 0–2000.
  final double gravity;

  /// Cone fraction of a full circle, 0–1.
  final double spread;

  /// Logical pixels/second, 0–1000.
  final double launchVelocity;

  /// Logical pixels, 1–16.
  final double particleSize;
  final double opacity;

  /// Maximum spin speed in radians/second, 0–20.
  final double rotation;
  final bool fade;
  final ReceiptConfettiOrigin origin;
  final Alignment alignment;
  final Offset offset;

  /// Launch angle in radians; default launches upward.
  final double direction;

  /// Identical configurations produce repeatable bursts.
  final int seed;

  /// Treat as immutable; 1–12 colors.
  final List<Color> colors;

  static const presets = <String, ReceiptConfettiConfig>{
    'off': ReceiptConfettiConfig(),
    'tiny': ReceiptConfettiConfig(
      enabled: true,
      particleCount: 12,
      particleSize: 3,
      duration: Duration(milliseconds: 650),
    ),
    'subtle': ReceiptConfettiConfig(enabled: true, particleCount: 24),
    'celebration': ReceiptConfettiConfig(
      enabled: true,
      particleCount: 64,
      spread: 1,
      duration: Duration(milliseconds: 1300),
    ),
    'colorBurst': ReceiptConfettiConfig(
      enabled: true,
      particleCount: 90,
      launchVelocity: 280,
      colors: [Colors.teal, Colors.amber, Colors.pink, Colors.blue],
    ),
    'monochrome': ReceiptConfettiConfig(
      enabled: true,
      particleCount: 24,
      colors: [Color(0xff666666), Color(0xff999999)],
    ),
    'brand': ReceiptConfettiConfig(
      enabled: true,
      colors: [Color(0xff245d48), Color(0xffa2d4b2)],
    ),
  };
}
