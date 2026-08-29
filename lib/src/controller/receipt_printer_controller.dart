import 'dart:typed_data';
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../interaction/receipt_rip_config.dart';
import '../interaction/receipt_confetti_config.dart';
import '../interaction/rip_engine.dart';
import '../interaction/receipt_motion_surface.dart';
import '../interaction/receipt_tear_scope.dart';
import '../interaction/confetti_painter.dart';

/// Bounded PNG capture options. No file is written or uploaded by the package.
@immutable
class ReceiptCaptureOptions {
  /// Lower [pixelRatio] for very tall documents. PNG is the only format.
  const ReceiptCaptureOptions({
    this.pixelRatio = 2,
    this.maxPixels = 16000000,
    this.backgroundColor = const Color(0x00000000),
    this.padding = 0,
  });

  /// Physical image pixels per logical pixel, independent of display DPR.
  final double pixelRatio;

  /// Upper bound on uncompressed output pixels, excluding codec overhead.
  final int maxPixels;

  /// Transparent by default; supply white for opaque output.
  final Color backgroundColor;

  /// Extra logical space to include painted shadows outside receipt bounds.
  final double padding;
}

/// Captures a mounted receipt independently of Studio and printer transport.
/// Own and dispose one controller per [ReceiptCapture] or ReceiptPrinter.
class ReceiptPrinterController extends ChangeNotifier {
  _ReceiptCaptureState? _host;
  bool _disposed = false;
  bool _capturing = false;

  /// Whether a mounted capture surface is attached.
  bool get isAttached => !_disposed && (_host?.mounted ?? false);

  /// Current lifecycle. Listen to this controller for progress/state changes.
  ReceiptRipState get ripState =>
      _host?._engine.state.value ?? ReceiptRipState.idle;

  /// Normalized gesture travel, from zero to the tear threshold.
  double get ripProgress => _host?._engine.progress ?? 0;

  /// Whether a finite confetti burst is running.
  bool get isCelebrating => _host?._engine.burst.isAnimating ?? false;
  RipEngine get _interaction {
    if (!isAttached) {
      throw StateError(
        'Attach an undisposed controller to a mounted receipt first.',
      );
    }
    return _host!._engine;
  }

  void _notifyInteraction() {
    if (!_disposed) notifyListeners();
  }

  /// Tears a ready, enabled receipt. Repeated in-flight calls share the flight.
  /// Reset or unmount cancels the flight and resolves without firing onRipped.
  Future<void> ripReceipt() async => _interaction.rip();

  /// Cancels active motion and returns the retained sheet to the printer.
  Future<void> resetReceipt() async => _interaction.reset();

  /// Cancels a pull/tear and springs back; also resets detached paper.
  Future<void> cancelRip() async => _interaction.reset();

  /// Explicit manual burst, or a host event such as a successful code copy.
  Future<void> triggerConfetti([
    ReceiptConfettiTrigger event = ReceiptConfettiTrigger.manual,
  ]) async => _interaction.celebrate(event);

  /// Captures the full laid-out receipt only, excluding the printer shell.
  /// Wait for fonts/images and a painted frame. Lazy viewports capture only
  /// their visible content; use natural content layout for a complete document.
  Future<Uint8List> captureReceipt({
    ReceiptCaptureOptions options = const ReceiptCaptureOptions(),
  }) => _capture(false, options);

  /// Captures the receipt plus printer shell, excluding surrounding application UI.
  Future<Uint8List> capturePrinterPreview({
    ReceiptCaptureOptions options = const ReceiptCaptureOptions(),
  }) => _capture(true, options);

  Future<Uint8List> _capture(
    bool printer,
    ReceiptCaptureOptions options,
  ) async {
    if (_capturing) throw StateError('A capture is already in progress.');
    final engine = _interaction;
    final host = _host;
    _capturing = true;
    try {
      if (printer && engine.config.enabled) {
        engine.capturing = true;
        engine.notifyFocus();
        await WidgetsBinding.instance.endOfFrame;
      }
      if (_host != host || !isAttached) {
        throw StateError(
          'The capture surface was replaced. Try again after painting.',
        );
      }
      return await _captureSurface(printer, options);
    } finally {
      if (engine.capturing) {
        engine.capturing = false;
        engine.notifyFocus();
      }
      _capturing = false;
    }
  }

  Future<Uint8List> _captureSurface(
    bool printer,
    ReceiptCaptureOptions options,
  ) async {
    if (!isAttached) {
      throw StateError(
        'Attach the controller to a mounted ReceiptPrinter or ReceiptCapture first.',
      );
    }
    if (!options.pixelRatio.isFinite ||
        options.pixelRatio <= 0 ||
        options.pixelRatio > 8 ||
        !options.padding.isFinite ||
        options.padding < 0 ||
        options.padding > 256 ||
        options.maxPixels <= 0) {
      throw ArgumentError(
        'Use a positive pixel ratio/budget and padding from 0 to 256.',
      );
    }
    final host = _host!;
    final key = printer ? host._printer : host._receipt;
    final boundary = key.currentContext?.findRenderObject();
    if (boundary is! _RenderCaptureBoundary ||
        !boundary.hasSize ||
        !boundary.hasPainted) {
      throw StateError('Wait for the first painted frame before capturing.');
    }
    if (boundary.debugNeedsPaint) {
      throw StateError('The receipt changed. Wait for the next painted frame.');
    }
    if (printer &&
        (_interaction.motion.isAnimating ||
            ripState == ReceiptRipState.pulling)) {
      throw StateError(
        'Wait for the paper to settle before capturing the printer preview. Receipt-only capture remains available.',
      );
    }
    var bounds = Offset.zero & boundary.size;
    if (printer) {
      final paper = host._receipt.currentContext?.findRenderObject();
      if (paper is RenderBox && paper.hasSize) {
        bounds = bounds.expandToInclude(
          MatrixUtils.transformRect(
            paper.getTransformTo(boundary),
            Offset.zero & paper.size,
          ),
        );
      }
    }
    bounds = bounds.inflate(options.padding);
    final width = (bounds.width * options.pixelRatio).ceil();
    final height = (bounds.height * options.pixelRatio).ceil();
    if (width <= 0 ||
        height <= 0 ||
        width > 16384 ||
        height > 16384 ||
        width * height > options.maxPixels) {
      throw ArgumentError(
        'Capture exceeds 16,384 pixels per side or the pixel budget. Reduce pixel ratio for this long receipt.',
      );
    }
    final image = await boundary.captureBounds(bounds, options.pixelRatio);
    ui.Image? flattened;
    try {
      if (options.backgroundColor.a > 0) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawColor(options.backgroundColor, BlendMode.src);
        canvas.drawImage(image, Offset.zero, Paint());
        final picture = recorder.endRecording();
        try {
          flattened = await picture.toImage(width, height);
        } finally {
          picture.dispose();
        }
      }
      final data = await (flattened ?? image).toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (data == null) {
        throw StateError('The engine could not encode the capture.');
      }
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      if (isAttached) {
        unawaited(_host!._engine.celebrate(ReceiptConfettiTrigger.onCapture));
      }
      return bytes;
    } finally {
      flattened?.dispose();
      image.dispose();
    }
  }

  /// Detaches the capture handle. Does not dispose application widgets.
  @override
  void dispose() {
    _disposed = true;
    _host = null;
    super.dispose();
  }
}

/// Attaches capture to arbitrary receipt content. [printerBuilder] optionally
/// surrounds the receipt with a shell; both export targets share one live tree.
class ReceiptCapture extends StatefulWidget {
  /// The child must be fully laid out/painted before calling capture.
  const ReceiptCapture({
    this.controller,
    required this.child,
    this.printerBuilder,
    this.interaction = const ReceiptRipConfig(),
    this.confetti = const ReceiptConfettiConfig(),
    this.ripCallbacks = const ReceiptRipCallbacks(),
    this.ready = true,
    super.key,
  });

  /// Externally owned handle; this widget never disposes it.
  final ReceiptPrinterController? controller;

  /// Optional gesture and celebration settings, also usable without a shell.
  final ReceiptRipConfig interaction;
  final ReceiptConfettiConfig confetti;
  final ReceiptRipCallbacks ripCallbacks;

  /// False disables pulling while the parent is feeding/processing paper.
  final bool ready;

  /// Receipt-only target.
  final Widget child;

  /// Optional shell composition. The provided receipt must appear exactly once.
  final Widget Function(BuildContext context, Widget receipt)? printerBuilder;
  @override
  State<ReceiptCapture> createState() => _ReceiptCaptureState();
}

class _ReceiptCaptureState extends State<ReceiptCapture>
    with TickerProviderStateMixin {
  final _receipt = GlobalKey(), _printer = GlobalKey();
  final _anchor = GlobalKey(), _scene = GlobalKey();
  final _ownedController = ReceiptPrinterController();
  late final _engine = RipEngine(this);
  bool _configuring = false;
  ReceiptPrinterController get controller =>
      widget.controller ?? _ownedController;
  void _changed() {
    if (!_configuring) controller._notifyInteraction();
  }

  void _configure() {
    _configuring = true;
    final events = widget.ripCallbacks;
    try {
      _engine.configure(
        widget.interaction,
        widget.confetti,
        ReceiptRipCallbacks(
          onStart: events.onStart == null
              ? null
              : () => _dispatch(events.onStart!),
          onProgress: events.onProgress == null
              ? null
              : (value) => _dispatch(() => events.onProgress!(value)),
          onThresholdReached: events.onThresholdReached == null
              ? null
              : () => _dispatch(events.onThresholdReached!),
          onRipped: events.onRipped == null
              ? null
              : () => _dispatch(events.onRipped!),
          onTear: events.onTear == null
              ? null
              : () => _dispatch(events.onTear!),
          onCancelled: events.onCancelled == null
              ? null
              : () => _dispatch(events.onCancelled!),
          onStateChanged: events.onStateChanged == null
              ? null
              : (value) => _dispatch(() => events.onStateChanged!(value)),
        ),
        widget.ready,
        MediaQuery.disableAnimationsOf(context),
      );
    } finally {
      _configuring = false;
    }
  }

  void _dispatch(VoidCallback event) {
    // Configuration can change during an ancestor build (for example OS motion
    // preferences). Host callbacks must not dirty that ancestor mid-build.
    if (_configuring) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) event();
      });
    } else {
      event();
    }
  }

  void _attach() {
    if (controller._disposed ||
        (controller._host != null && controller._host != this)) {
      throw StateError(
        'Use a separate, undisposed ReceiptPrinterController for each mounted receipt.',
      );
    }
    controller._host = this;
  }

  @override
  void initState() {
    super.initState();
    _attach();
    _engine.addListener(_changed);
    _engine.burst.addStatusListener(_burstChanged);
  }

  void _burstChanged(AnimationStatus _) => _changed();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _configure();
  }

  @override
  void didUpdateWidget(ReceiptCapture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final old = oldWidget.controller ?? _ownedController;
      if (old._host == this) old._host = null;
      _attach();
    }
    _configure();
  }

  @override
  void deactivate() {
    // A responsive parent may replace this host before the old State disposes.
    if (controller._host == this) controller._host = null;
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _attach();
  }

  @override
  void dispose() {
    if (controller._host == this) controller._host = null;
    _engine.dispose();
    _ownedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final receipt = _CaptureBoundary(key: _receipt, child: widget.child);
    final moving = widget.interaction.enabled
        ? ReceiptMotionSurface(
            engine: _engine,
            anchorKey: _anchor,
            child: receipt,
          )
        : SizedBox(key: _anchor, child: receipt);
    return ValueListenableBuilder(
      valueListenable: _engine.state,
      child: moving,
      builder: (context, _, paper) => ReceiptTearScope(
        config: widget.interaction,
        separated: _engine.separated,
        child: Stack(
          key: _scene,
          clipBehavior: Clip.none,
          children: [
            _CaptureBoundary(
              key: _printer,
              child: Builder(
                builder: (context) =>
                    widget.printerBuilder?.call(context, paper!) ?? paper!,
              ),
            ),
            if (widget.confetti.enabled)
              Positioned.fill(
                child: ExcludeSemantics(
                  child: IgnorePointer(
                    child: CustomPaint(
                      isComplex: true,
                      willChange: true,
                      painter: ConfettiPainter(
                        config: widget.confetti,
                        tearOffset: widget.interaction.tearOffset,
                        animation: _engine.burst,
                        paperBounds: () {
                          final anchor = _anchor.currentContext
                              ?.findRenderObject();
                          final scene = _scene.currentContext
                              ?.findRenderObject();
                          if (anchor is! RenderBox ||
                              scene is! RenderBox ||
                              !anchor.hasSize) {
                            return Rect.zero;
                          }
                          return MatrixUtils.transformRect(
                            anchor.getTransformTo(scene),
                            Offset.zero & anchor.size,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CaptureBoundary extends SingleChildRenderObjectWidget {
  const _CaptureBoundary({required super.child, super.key});
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCaptureBoundary();
}

class _RenderCaptureBoundary extends RenderRepaintBoundary {
  bool get hasPainted => layer != null;
  Future<ui.Image> captureBounds(Rect bounds, double pixelRatio) =>
      (layer! as OffsetLayer).toImage(bounds, pixelRatio: pixelRatio);
}
