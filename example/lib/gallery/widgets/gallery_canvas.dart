import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../gallery_controller.dart';
import 'gallery_printer.dart';
import 'gallery_canvas_toolbar.dart';

class GalleryCanvas extends StatelessWidget {
  const GalleryCanvas({required this.controller, super.key});
  final GalleryController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = controller.darkCanvas;

    final bgColor = isDark
        ? const Color(0xff14181c)
        : colors.surfaceContainerLow;

    return ColoredBox(
      color: bgColor,
      child: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, box) {
                final width = controller.config.shell.width;
                final printer = SizedBox(
                  width: width,
                  child: GalleryPrinter(controller: controller),
                );

                if (controller.fit) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(28, 20, 28, 40),
                    child: Center(
                      child: FittedBox(fit: BoxFit.contain, child: printer),
                    ),
                  );
                }

                final scale =
                    math.min(1.0, (box.maxWidth - 64) / width) *
                    controller.zoom;

                return SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: math.max(box.maxWidth, width * scale + 64),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(32, 36, 32, 100),
                        child: Center(
                          child: SizedBox(
                            width: width * scale,
                            child: FittedBox(
                              fit: BoxFit.fitWidth,
                              child: printer,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 14,
            right: 14,
            child: GalleryCanvasToolbar(controller: controller),
          ),
        ],
      ),
    );
  }
}
