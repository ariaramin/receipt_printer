import 'receipt_confetti_config.dart';
import 'receipt_rip_config.dart';

/// Release-mode validation prevents invalid simulations and unbounded painters.
void validateInteraction(ReceiptRipConfig rip, ReceiptConfettiConfig confetti) {
  void range(num value, num min, num max, String name) {
    if (!value.isFinite || value < min || value > max) {
      throw ArgumentError.value(value, name, 'Expected $min–$max.');
    }
  }

  final p = rip.physics;
  range(p.threshold, 16, 500, 'threshold');
  range(p.resistance, 0, 4, 'resistance');
  range(p.maxPull, 16, 500, 'maxPull');
  range(p.spring, 20, 1000, 'spring');
  range(p.damping, 5, 100, 'damping');
  range(p.flingVelocity, 100, 5000, 'flingVelocity');
  range(p.velocityMultiplier, 0, 1, 'velocityMultiplier');
  range(p.gravity, 0, 2000, 'gravity');
  range(p.rotation, 0, .3, 'rotation');
  range(p.detachDistance, 0, 240, 'detachDistance');
  range(p.duration.inMilliseconds, 100, 1500, 'duration');
  range(rip.resetDelay.inMilliseconds, 100, 30000, 'resetDelay');
  range(rip.tearOffset, 0, 48, 'tearOffset');
  range(rip.lineThickness, 0, 4, 'lineThickness');
  range(rip.dash, 1, 24, 'dash');
  range(rip.gap, 1, 24, 'gap');
  range(rip.tearEdge.depth, 0, 24, 'tearDepth');
  range(rip.tearEdge.frequency, 1, 128, 'tearFrequency');
  range(rip.tearEdge.roughness, 0, 1, 'tearRoughness');
  if (rip.tearEdge.pattern.isEmpty || rip.tearEdge.pattern.length > 64) {
    throw ArgumentError('Use 1–64 custom tear samples.');
  }
  for (final sample in rip.tearEdge.pattern) {
    range(sample, 0, 1, 'tearSample');
  }
  for (final value in [rip.grabArea.width, rip.grabArea.height]) {
    if (value != null) range(value, 48, 1000, 'grabArea');
  }
  range(rip.grabArea.alignment.x, -1, 1, 'grabAlignmentX');
  range(rip.grabArea.alignment.y, -1, 1, 'grabAlignmentY');
  range(confetti.particleCount, 0, 160, 'particleCount');
  range(confetti.duration.inMilliseconds, 100, 3000, 'confettiDuration');
  range(confetti.gravity, 0, 2000, 'confettiGravity');
  range(confetti.spread, 0, 1, 'spread');
  range(confetti.launchVelocity, 0, 1000, 'launchVelocity');
  range(confetti.particleSize, 1, 16, 'particleSize');
  range(confetti.opacity, 0, 1, 'opacity');
  range(confetti.rotation, 0, 20, 'rotation');
  range(confetti.direction, -7, 7, 'direction');
  range(confetti.offset.dx, -1000, 1000, 'originX');
  range(confetti.offset.dy, -1000, 1000, 'originY');
  range(confetti.alignment.x, -1, 1, 'alignmentX');
  range(confetti.alignment.y, -1, 1, 'alignmentY');
  if (confetti.colors.isEmpty || confetti.colors.length > 12) {
    throw ArgumentError('Use 1–12 confetti colors.');
  }
}
