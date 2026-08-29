import 'package:flutter/material.dart';

import '../gallery_controller.dart';

class GalleryCanvasToolbar extends StatelessWidget {
  const GalleryCanvasToolbar({required this.controller, super.key});
  final GalleryController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = controller.darkCanvas;

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xee1e293b)
              : colors.surface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark
                ? const Color(0xff334155)
                : colors.outlineVariant.withValues(alpha: 0.6),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton.tonalIcon(
                onPressed: controller.config.rip.enabled
                    ? controller.rip
                    : null,
                icon: const Icon(Icons.content_cut_rounded, size: 14),
                label: const Text('Tear'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 30),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              OutlinedButton.icon(
                onPressed: controller.resetPaper,
                icon: const Icon(Icons.refresh_rounded, size: 14),
                label: const Text('Feed'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 30),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  side: BorderSide(
                    color: isDark
                        ? const Color(0xff475569)
                        : colors.outlineVariant,
                  ),
                  textStyle: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Celebrate with confetti',
                onPressed: () => controller.capture.triggerConfetti(),
                icon: const Icon(Icons.celebration_outlined, size: 16),
                style: IconButton.styleFrom(
                  minimumSize: const Size(30, 30),
                  padding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 1,
                height: 18,
                color: isDark
                    ? const Color(0xff334155)
                    : Theme.of(context).dividerColor,
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: 'Zoom out',
                onPressed: () => controller.scale(controller.zoom - 0.1),
                icon: const Icon(Icons.remove_rounded, size: 16),
                style: IconButton.styleFrom(
                  minimumSize: const Size(28, 28),
                  padding: EdgeInsets.zero,
                ),
              ),
              InkWell(
                onTap: controller.fitCanvas,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Text(
                    controller.fit
                        ? 'Fit'
                        : '${(controller.zoom * 100).round()}%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Zoom in',
                onPressed: () => controller.scale(controller.zoom + 0.1),
                icon: const Icon(Icons.add_rounded, size: 16),
                style: IconButton.styleFrom(
                  minimumSize: const Size(28, 28),
                  padding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(width: 5),
              Container(
                width: 1,
                height: 16,
                color: isDark
                    ? const Color(0xff334155)
                    : Theme.of(context).dividerColor,
              ),
              const SizedBox(width: 5),
              IconButton(
                tooltip: controller.darkCanvas
                    ? 'Switch to light canvas'
                    : 'Switch to dark canvas',
                onPressed: controller.canvas,
                icon: Icon(
                  controller.darkCanvas
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  size: 16,
                ),
                style: IconButton.styleFrom(
                  minimumSize: const Size(28, 28),
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
