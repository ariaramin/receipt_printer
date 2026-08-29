import 'package:flutter/material.dart';

import '../gallery_controller.dart';
import 'gallery_input.dart';

class GallerySectionEditor extends StatelessWidget {
  const GallerySectionEditor({
    required this.controller,
    required this.section,
    super.key,
  });
  final GalleryController controller;
  final int section;
  @override
  Widget build(BuildContext context) {
    final receipt = controller.config.receipt;
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(receipt.sections[section].title ?? 'Details'),
      initiallyExpanded: true,
      children: [
        GalleryInput(
          label: 'Section heading',
          value: receipt.sections[section].title ?? '',
          onChanged: (v) => controller.sectionTitle(section, v as String),
        ),
        ...List.generate(receipt.sections[section].rows.length, (index) {
          final row = receipt.sections[section].rows[index];
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: GalleryInput(
                  label: 'Label',
                  value: row.label,
                  onChanged: (v) =>
                      controller.detail(section, index, label: v as String),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GalleryInput(
                  label: row.label,
                  value: row.value,
                  onChanged: (v) =>
                      controller.detail(section, index, value: v as String),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}
