import 'package:flutter/material.dart';

import '../gallery_controller.dart';
import 'gallery_input.dart';
import 'gallery_section_editor.dart';

class GalleryRowsEditor extends StatelessWidget {
  const GalleryRowsEditor({required this.controller, super.key});
  final GalleryController controller;
  @override
  Widget build(BuildContext context) {
    final receipt = controller.config.receipt;
    return Column(
      children: [
        ...List.generate(
          receipt.sections.length,
          (section) =>
              GallerySectionEditor(controller: controller, section: section),
        ),
        if (receipt.totals.isNotEmpty)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Totals'),
            children: List.generate(receipt.totals.length, (index) {
              final total = receipt.totals[index];
              return Row(
                children: [
                  Expanded(
                    child: GalleryInput(
                      label: 'Total label',
                      value: total.label,
                      validate: (v) =>
                          v.trim().isEmpty ? 'Enter a total label.' : null,
                      onChanged: (v) =>
                          controller.total(index, label: v as String),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GalleryInput(
                      label: 'Amount (cents)',
                      value: total.amount,
                      validate: (v) =>
                          GalleryController.validateAmount(v, signed: true),
                      onChanged: (v) =>
                          controller.total(index, amount: v as int),
                    ),
                  ),
                ],
              );
            }),
          ),
        if (receipt.metadata.isNotEmpty)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Transaction details'),
            children: List.generate(receipt.metadata.length, (index) {
              final row = receipt.metadata[index];
              return GalleryInput(
                label: row.label,
                value: row.value,
                onChanged: (v) =>
                    controller.detail(-1, index, value: v as String),
              );
            }),
          ),
      ],
    );
  }
}
