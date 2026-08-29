import 'package:flutter/material.dart';

import '../gallery_controller.dart';
import 'gallery_input.dart';

class GalleryItemEditor extends StatelessWidget {
  const GalleryItemEditor({
    required this.index,
    required this.controller,
    super.key,
  });
  final int index;
  final GalleryController controller;
  @override
  Widget build(BuildContext context) {
    final item = controller.config.receipt.items[index];
    return Column(
      children: [
        GalleryInput(
          label: 'Item ${index + 1}',
          value: item.title,
          validate: (v) => v.trim().isEmpty ? 'Enter an item title.' : null,
          onChanged: (v) => controller.itemField(index, 'title', v),
          suffix: IconButton(
            tooltip: 'Remove item ${index + 1}',
            onPressed: () => controller.item(index, null),
            icon: const Icon(Icons.close, size: 16),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: GalleryInput(
                label: 'Quantity',
                value: '${item.quantityMillis / 1000}',
                validate: GalleryController.validateQuantity,
                onChanged: (v) => controller.itemField(index, 'quantity', v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GalleryInput(
                label: 'Price (cents)',
                value: item.unitPrice,
                validate: GalleryController.validateAmount,
                onChanged: (v) => controller.itemField(index, 'price', v),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
