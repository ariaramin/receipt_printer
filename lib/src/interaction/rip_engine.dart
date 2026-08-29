import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'receipt_confetti_config.dart';
import 'receipt_rip_config.dart';
import 'validate_interaction.dart';

/// Internal gesture/animation owner. Receipt data never enters this state machine.
class RipEngine extends ChangeNotifier {
  RipEngine(TickerProvider vsync)
    : motion = AnimationController.unbounded(vsync: vsync),
      burst = AnimationController(
        vsync: vsync,
        duration: const Duration(seconds: 1),
      ) {
    motion.addListener(_tick);
  }
  final AnimationController motion, burst;
  final state = ValueNotifier(ReceiptRipState.idle);
  ReceiptRipConfig config = const ReceiptRipConfig();
  ReceiptConfettiConfig confetti = const ReceiptConfettiConfig();
  ReceiptRipCallbacks callbacks = const ReceiptRipCallbacks();
  bool ready = true, reduced = false, touched = false, focused = false;
  bool capturing = false;
  bool _disposed = false, _torn = false;
  Offset offset = Offset.zero,
      _travel = Offset.zero,
      _from = Offset.zero,
      _velocity = Offset.zero,
      _activeVector = const Offset(0, 1);
  double angle = 0,
      _fromAngle = 0,
      progress = 0,
      _lastProgress = -1,
      _fromProgress = 0;
  int _epoch = 0;
  Timer? _resetTimer;
  Future<void>? _operation;
  bool get separated => _torn;
  bool get canPull =>
      ready &&
      config.enabled &&
      !_torn &&
      (state.value == ReceiptRipState.idle ||
          state.value == ReceiptRipState.pulling);
  void notifyFocus() {
    if (!_disposed) notifyListeners();
  }

  Offset get axis => switch (config.direction) {
    ReceiptRipDirection.down => const Offset(0, 1),
    ReceiptRipDirection.up => const Offset(0, -1),
    ReceiptRipDirection.left => const Offset(-1, 0),
    ReceiptRipDirection.right => const Offset(1, 0),
    ReceiptRipDirection.all || ReceiptRipDirection.any => _activeVector,
  };

  double project(Offset value) {
    if (config.direction.isOmnidirectional) {
      return value.distance;
    }
    return value.dx * axis.dx + value.dy * axis.dy;
  }

  void configure(
    ReceiptRipConfig next,
    ReceiptConfettiConfig celebration,
    ReceiptRipCallbacks events,
    bool isReady,
    bool reduce,
  ) {
    validateInteraction(next, celebration);
    final changed = !identical(next, config) || isReady != ready;
    final printed = !ready && isReady;
    config = next;
    confetti = celebration;
    callbacks = events;
    final wasReduced = reduced;
    ready = isReady;
    reduced = reduce || next.reduceMotion;
    burst.duration = celebration.duration;
    if (changed) clear();
    if (!wasReduced && reduced && motion.isAnimating) {
      if (state.value == ReceiptRipState.ripping) {
        _epoch++;
        motion.stop();
        offset = axis * 24;
        angle = 0;
        _state(ReceiptRipState.detached);
        callbacks.onRipped?.call();
      } else {
        clear();
      }
    }
    if (reduced || !celebration.enabled) {
      burst.stop();
      burst.value = 0;
    }
    if (printed) unawaited(celebrate(ReceiptConfettiTrigger.onPrinted));
  }

  void _state(ReceiptRipState value) {
    if (_disposed || state.value == value) return;
    state.value = value;
    callbacks.onStateChanged?.call(value);
    if (!_disposed) notifyListeners();
  }

  void _progress(double value) {
    progress = value.clamp(0, 1);
    if ((progress - _lastProgress).abs() >= .01 ||
        progress == 0 ||
        progress == 1) {
      if (_lastProgress != progress) callbacks.onProgress?.call(progress);
      _lastProgress = progress;
    }
  }

  void begin() {
    if (!canPull) return;
    motion.stop();
    _epoch++;
    _resetTimer?.cancel();
    touched = true;
    _travel = Offset.zero;
    _activeVector = config.direction.isOmnidirectional
        ? const Offset(0, 1)
        : axis;
    _state(ReceiptRipState.pulling);
    if (!_disposed && state.value == ReceiptRipState.pulling) {
      callbacks.onStart?.call();
    }
  }

  void drag(Offset delta) {
    if (state.value != ReceiptRipState.pulling) return;
    _travel += delta;
    final p = config.physics;

    if (config.direction.isOmnidirectional) {
      final distance = _travel.distance;
      if (distance > 0.001) {
        _activeVector = _travel / distance;
      }
      final displacement =
          (distance / (1 + p.resistance * distance / p.maxPull)).clamp(
            0.0,
            p.maxPull,
          );
      offset = _activeVector * displacement;
      _progress(distance / p.threshold);
      if (_disposed || state.value != ReceiptRipState.pulling) return;
      angle = reduced
          ? 0
          : (_travel.dx / 400).clamp(-p.rotation, p.rotation) * progress;
      notifyListeners();
      if (progress >= 1) unawaited(rip());
      return;
    }

    final distance = math.max(0.0, project(_travel));
    final displacement = (distance / (1 + p.resistance * distance / p.maxPull))
        .clamp(0.0, p.maxPull);
    final cross = _travel - axis * project(_travel);
    offset =
        axis * displacement +
        Offset(cross.dx.clamp(-16.0, 16.0), cross.dy.clamp(-16.0, 16.0)) * .25;
    _progress(distance / p.threshold);
    if (_disposed || state.value != ReceiptRipState.pulling) return;
    angle = reduced
        ? 0
        : ((cross.dx + cross.dy) / 400).clamp(-p.rotation, p.rotation) *
              progress;
    notifyListeners();
    if (progress >= 1) unawaited(rip());
  }

  void release(Offset velocity) {
    if (state.value != ReceiptRipState.pulling) return;
    final isFling =
        config.fling &&
        progress >= .15 &&
        (config.direction.isOmnidirectional
            ? velocity.distance >= config.physics.flingVelocity &&
                  (velocity.dx * _travel.dx + velocity.dy * _travel.dy >= 0)
            : project(velocity) >= config.physics.flingVelocity);
    if (isFling) {
      unawaited(rip(velocity: velocity));
    } else {
      unawaited(reset(cancelled: true));
    }
  }

  Future<void> rip({Offset velocity = Offset.zero}) {
    if (_disposed || !ready || !config.enabled) {
      return Future.error(
        StateError('Enable ripping on a mounted, completely printed receipt.'),
      );
    }
    if (state.value == ReceiptRipState.ripping ||
        state.value == ReceiptRipState.armed) {
      return _operation ?? Future.value();
    }
    if (state.value == ReceiptRipState.resetting) clear();
    if (_torn) return Future.value();
    if (state.value != ReceiptRipState.pulling) begin();
    if (_disposed || state.value != ReceiptRipState.pulling) {
      return Future.value();
    }
    final commandEpoch = _epoch;
    _progress(1);
    if (_disposed || commandEpoch != _epoch) return Future.value();
    _state(ReceiptRipState.armed);
    if (_disposed || commandEpoch != _epoch) return Future.value();
    callbacks.onThresholdReached?.call();
    if (_disposed || commandEpoch != _epoch) return Future.value();
    if (config.haptics && config.thresholdHaptic) unawaited(_haptic(false));
    _from = offset;
    _fromAngle = angle;
    _velocity = Offset(
      velocity.dx.clamp(-3000.0, 3000.0),
      velocity.dy.clamp(-3000.0, 3000.0),
    );
    _torn = true;
    _state(ReceiptRipState.ripping);
    if (_disposed || commandEpoch != _epoch) return Future.value();
    callbacks.onTear?.call();
    if (_disposed || commandEpoch != _epoch) return Future.value();
    if (config.haptics && config.tearHaptic) unawaited(_haptic(true));
    unawaited(celebrate(ReceiptConfettiTrigger.onRip));
    final epoch = ++_epoch;
    return _operation = _fly(epoch);
  }

  Future<void> _fly(int epoch) async {
    motion.stop();
    motion.value = 0;
    if (reduced) {
      offset = axis * 24;
      angle = 0;
    } else {
      try {
        await motion
            .animateTo(
              1,
              duration: config.physics.duration,
              curve: Curves.linear,
            )
            .orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (_disposed || epoch != _epoch) return;
    _state(ReceiptRipState.detached);
    if (_disposed || epoch != _epoch) return;
    callbacks.onRipped?.call();
    if (_disposed || epoch != _epoch) return;
    if (config.autoReset) {
      _resetTimer = Timer(config.resetDelay, () => unawaited(reset()));
    }
  }

  Future<void> reset({bool cancelled = false}) {
    if (_disposed) {
      return Future.error(StateError('Receipt interaction is disposed.'));
    }
    _resetTimer?.cancel();
    final active =
        state.value == ReceiptRipState.pulling ||
        state.value == ReceiptRipState.ripping ||
        state.value == ReceiptRipState.armed;
    final epoch = ++_epoch;
    motion.stop();
    _from = offset;
    _fromAngle = angle;
    _fromProgress = progress;
    if (active || cancelled) callbacks.onCancelled?.call();
    _state(ReceiptRipState.resetting);
    return _operation = _return(epoch);
  }

  Future<void> _return(int epoch) async {
    if (!reduced && (_from.distance > .01 || _fromAngle.abs() > .001)) {
      motion.value = 1;
      try {
        await motion
            .animateWith(
              SpringSimulation(
                SpringDescription(
                  mass: 1,
                  stiffness: config.physics.spring,
                  damping: config.physics.damping,
                ),
                1,
                0,
                0,
                tolerance: const Tolerance(distance: .001, velocity: .001),
              ),
            )
            .orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (_disposed || epoch != _epoch) return;
    offset = Offset.zero;
    angle = 0;
    _torn = false;
    _activeVector = const Offset(0, 1);
    _progress(0);
    _state(ReceiptRipState.idle);
  }

  void _tick() {
    if (_disposed) return;
    if (state.value == ReceiptRipState.ripping && !reduced) {
      final t = motion.value.clamp(0.0, 1.0);
      final seconds = config.physics.duration.inMicroseconds / 1000000 * t;
      final eased = Curves.easeOutCubic.transform(t);
      offset =
          _from +
          axis * (config.physics.detachDistance * eased) +
          _velocity * (config.physics.velocityMultiplier * seconds) +
          Offset(0, .5 * config.physics.gravity * seconds * seconds);
      angle = _fromAngle + config.physics.rotation * math.sin(t * math.pi / 2);
    } else if (state.value == ReceiptRipState.resetting) {
      offset = _from * motion.value;
      angle = _fromAngle * motion.value;
      _progress(_fromProgress * motion.value.abs().clamp(0.0, 1.0));
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> celebrate(ReceiptConfettiTrigger event) async {
    if (_disposed ||
        reduced ||
        !confetti.enabled ||
        confetti.particleCount == 0) {
      return;
    }
    if (event != ReceiptConfettiTrigger.manual && confetti.trigger != event) {
      return;
    }
    try {
      await burst.forward(from: 0).orCancel;
    } on TickerCanceled {
      /* Replaced burst or disposed host. */
    }
  }

  Future<void> _haptic(bool tear) async {
    try {
      await (tear
          ? HapticFeedback.lightImpact()
          : HapticFeedback.selectionClick());
    } on MissingPluginException {
      /* Haptics are optional. */
    } on PlatformException {
      /* Unsupported device/browser. */
    }
  }

  void clear() {
    _epoch++;
    motion.stop();
    _resetTimer?.cancel();
    offset = Offset.zero;
    angle = 0;
    _torn = false;
    _activeVector = const Offset(0, 1);
    _progress(0);
    _state(ReceiptRipState.idle);
  }

  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    _resetTimer?.cancel();
    motion.dispose();
    burst.dispose();
    state.dispose();
    super.dispose();
  }
}
