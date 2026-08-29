import 'package:flutter/widgets.dart';

import '../models/receipt_printer_stage.dart';
import '../rendering/feed_curve.dart';

class ReceiptFeed extends StatefulWidget {
  const ReceiptFeed({
    required this.child,
    required this.stage,
    required this.duration,
    super.key,
  });
  final Widget child;
  final ReceiptPrinterStage stage;
  final Duration duration;
  @override
  State<ReceiptFeed> createState() => _ReceiptFeedState();
}

class _ReceiptFeedState extends State<ReceiptFeed>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late final Animation<Offset> _offset = Tween(
    begin: const Offset(0, -.96),
    end: Offset.zero,
  ).animate(_controller.drive(CurveTween(curve: const FeedCurve())));
  bool _reduced = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (!_initialized || reduced != _reduced) {
      _initialized = true;
      _reduced = reduced;
      _sync();
    }
  }

  @override
  void didUpdateWidget(ReceiptFeed oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage != widget.stage ||
        oldWidget.duration != widget.duration) {
      _sync();
    }
  }

  void _sync() {
    if (widget.duration.isNegative) {
      throw ArgumentError.value(
        widget.duration,
        'duration',
        'Must be nonnegative',
      );
    }
    _controller.duration = widget.duration;
    switch (widget.stage) {
      case ReceiptPrinterStage.processing:
        _controller.value = 0;
      case ReceiptPrinterStage.complete:
        _controller.value = 1;
      case ReceiptPrinterStage.printing:
        if (_reduced || widget.duration == Duration.zero) {
          _controller.value = 1;
        } else {
          _controller.forward(from: 0);
        }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    // Retain child state across stages; only the clipping policy changes.
    clipBehavior: widget.stage == ReceiptPrinterStage.complete
        ? Clip.none
        : Clip.hardEdge,
    child: IgnorePointer(
      ignoring: widget.stage != ReceiptPrinterStage.complete,
      child: ExcludeSemantics(
        excluding: widget.stage != ReceiptPrinterStage.complete,
        child: SlideTransition(position: _offset, child: widget.child),
      ),
    ),
  );
}
