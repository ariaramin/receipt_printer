import 'package:flutter/material.dart';
import 'package:receipt_printer/receipt_printer.dart';

import '../gallery_controller.dart';
import 'gallery_input.dart';
import 'gallery_item_editor.dart';
import 'gallery_rows_editor.dart';
import 'gallery_code_editor.dart';

class GalleryReceiptEditor extends StatelessWidget {
  const GalleryReceiptEditor({required this.controller, super.key});
  final GalleryController controller;
  @override
  Widget build(BuildContext context) {
    final receipt = controller.config.receipt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GalleryInput(
          label: 'Title / business name',
          value: receipt.title ?? '',
          onChanged: (v) => controller.title(v as String),
        ),
        GalleryInput(
          label: 'Subtitle / business information',
          value: receipt.subtitle ?? '',
          onChanged: (v) => controller.subtitle(v as String),
        ),
        if (receipt.items.isNotEmpty)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text('Items (${receipt.items.length})'),
            children: [
              ...List.generate(
                receipt.items.length,
                (index) =>
                    GalleryItemEditor(index: index, controller: controller),
              ),
              TextButton.icon(
                onPressed: () => controller.item(
                  receipt.items.length,
                  ReceiptItem(title: 'New item', unitPrice: 100),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add item'),
              ),
            ],
          ),
        if (receipt.items.isEmpty && receipt.sections.isEmpty)
          TextButton(
            onPressed: () => controller.item(
              0,
              ReceiptItem(title: 'New item', unitPrice: 100),
            ),
            child: const Text('Add item'),
          ),
        GalleryRowsEditor(controller: controller),
        GalleryInput(
          label: 'Footer',
          value: receipt.footer ?? '',
          onChanged: (v) => controller.footer(v as String),
        ),
        GalleryCodeEditor(controller: controller),
        const Divider(),
        const SizedBox(height: 20),
      ],
    );
  }
}
