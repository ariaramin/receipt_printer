import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

import 'rip_engine.dart';

class ReceiptGrabRegion extends StatelessWidget {
  const ReceiptGrabRegion({required this.engine, super.key});
  final RipEngine engine;
  @override
  Widget build(BuildContext context) {
    final c = engine.config;
    return LayoutBuilder(
      builder: (context, box) => Align(
        alignment: c.grabArea.alignment,
        child: SizedBox(
          height: c.grabArea.height?.clamp(0, box.maxHeight),
          width: c.grabArea.width?.clamp(0, box.maxWidth),
          child: Focus(
            onFocusChange: (value) {
              engine.focused = value;
              engine.notifyFocus();
            },
            onKeyEvent: (_, event) {
              if (event is! KeyDownEvent) return KeyEventResult.ignored;
              if (event.logicalKey == LogicalKeyboardKey.escape) {
                engine.reset();
                return KeyEventResult.handled;
              }
              if (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space) {
                engine.separated ? engine.reset() : engine.rip();
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: Semantics(
              excludeSemantics: true,
              button: true,
              label: engine.separated ? c.resetLabel : c.tearLabel,
              onTap: () => engine.separated ? engine.reset() : engine.rip(),
              child: MouseRegion(
                cursor: engine.canPull
                    ? (engine.progress > 0
                          ? SystemMouseCursors.grabbing
                          : SystemMouseCursors.grab)
                    : SystemMouseCursors.basic,
                child: GestureDetector(
                  dragStartBehavior: DragStartBehavior.down,
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onPanStart: engine.canPull ? (_) => engine.begin() : null,
                  onPanUpdate: engine.canPull
                      ? (details) => engine.drag(details.delta)
                      : null,
                  onPanEnd: (details) =>
                      engine.release(details.velocity.pixelsPerSecond),
                  onPanCancel: () {
                    if (!engine.separated) engine.reset(cancelled: true);
                  },
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: engine.focused && !engine.capturing
                          ? Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 2,
                            )
                          : null,
                    ),
                    child: Align(
                      alignment: switch (c.grabArea.alignment) {
                        Alignment.topCenter ||
                        Alignment.topLeft ||
                        Alignment.topRight => Alignment.topCenter,
                        Alignment.centerLeft => Alignment.centerLeft,
                        Alignment.centerRight => Alignment.centerRight,
                        _ => Alignment.bottomCenter,
                      },
                      child:
                          !engine.capturing &&
                              c.showHint &&
                              (!engine.touched || engine.focused)
                          ? Padding(
                              padding: const EdgeInsets.all(8),
                              child: Material(
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(20),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    engine.separated ? c.resetLabel : c.hint,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium,
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
