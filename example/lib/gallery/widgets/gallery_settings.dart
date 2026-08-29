import 'package:flutter/material.dart';

import '../gallery_controller.dart';
import '../gallery_fields.dart';
import 'gallery_field_control.dart';
import 'gallery_receipt_editor.dart';
import 'gallery_input.dart';

class GallerySettings extends StatelessWidget {
  const GallerySettings({required this.controller, super.key});
  final GalleryController controller;
  @override
  Widget build(BuildContext context) {
    final fields = galleryFields[controller.group] ?? [];
    return ListView(
      key: PageStorageKey(controller.group),
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Make it yours',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: controller.reset,
              child: const Text('Reset preset'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (controller.group == 'Receipt')
          GalleryReceiptEditor(controller: controller),
        ...fields
            .where((f) => !f.advanced)
            .map(
              (field) =>
                  GalleryFieldControl(field: field, controller: controller),
            ),
        if (controller.group == 'Interaction')
          GalleryInput(
            label: 'Custom audio asset (optional)',
            value: controller.config.soundAsset,
            onChanged: (v) => controller.soundAsset(v as String),
            help: 'Asset must exist in your app. Leave empty for bundled web audio.',
          ),
        if (fields.any((f) => f.advanced))
          ExpansionTile(
            title: const Text('Advanced'),
            tilePadding: EdgeInsets.zero,
            children: fields
                .where((f) => f.advanced)
                .map(
                  (field) =>
                      GalleryFieldControl(field: field, controller: controller),
                )
                .toList(),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => controller.open(
            'https://pub.dev/documentation/receipt_printer/latest/',
          ),
          icon: const Icon(Icons.menu_book_outlined, size: 14),
          label: const Text('API Reference (pub.dev)'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
        ),
      ],
    );
  }
}
