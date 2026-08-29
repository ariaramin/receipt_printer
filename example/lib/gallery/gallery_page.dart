import 'package:flutter/material.dart';
import 'package:receipt_printer/receipt_printer.dart';

import 'gallery_controller.dart';
import 'widgets/gallery_header.dart';
import 'widgets/gallery_presets.dart';
import 'widgets/gallery_canvas.dart';
import 'widgets/gallery_inspector.dart';

class GalleryPage extends StatelessWidget {
  const GalleryPage({required this.controller, super.key});
  final GalleryController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final narrow = box.maxWidth < 1000;
            final intro = Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'A little paper. A lot of personality.',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Interactive thermal printer simulator for Flutter. Custom shell housing, paper physics & edge shapes.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 12,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (!narrow)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer
                            .withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary
                              .withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            size: 14,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${ReceiptPrinterPreset.all.length} PRESETS · PUBLIC FLUTTER API',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
            final canvas = GalleryCanvas(controller: controller);
            final inspector = GalleryInspector(controller: controller);
            if (narrow) {
              return ListView(
                children: [
                  GalleryHeader(controller: controller),
                  intro,
                  GalleryPresets(controller: controller),
                  SizedBox(
                    height: box.maxHeight.clamp(450, 620).toDouble(),
                    child: canvas,
                  ),
                  SizedBox(height: 680, child: inspector),
                ],
              );
            }
            return Column(
              children: [
                GalleryHeader(controller: controller),
                intro,
                GalleryPresets(controller: controller),
                const Divider(),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: canvas),
                      const VerticalDivider(width: 1),
                      SizedBox(width: 380, child: inspector),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
