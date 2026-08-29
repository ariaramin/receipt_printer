import 'package:flutter/material.dart';
import 'package:receipt_printer/receipt_printer.dart';

import '../gallery_controller.dart';
import 'gallery_input.dart';

class GalleryCodeEditor extends StatelessWidget {
  const GalleryCodeEditor({required this.controller, super.key});
  final GalleryController controller;
  @override
  Widget build(BuildContext context) {
    final receipt = controller.config.receipt;
    return Column(
      children: [
        DropdownButtonFormField<String>(
          initialValue: receipt.code?.type.name ?? 'none',
          key: ValueKey('code-type-${receipt.code?.type}'),
          decoration: const InputDecoration(labelText: 'Scannable code'),
          items: const [
            DropdownMenuItem(value: 'none', child: Text('None')),
            DropdownMenuItem(value: 'qr', child: Text('QR code')),
            DropdownMenuItem(value: 'barcode', child: Text('Barcode')),
          ],
          onChanged: (type) => controller.code(
            receipt.code?.data ?? 'EXAMPLE-001',
            type == 'none' ? null : ReceiptCodeType.values.byName(type!),
          ),
        ),
        const SizedBox(height: 16),
        if (receipt.code != null)
          GalleryInput(
            label: 'Code payload',
            value: receipt.code!.data,
            validate: (value) {
              try {
                ReceiptCode(data: value, type: receipt.code!.type);
                return null;
              } on FormatException catch (e) {
                return e.message;
              }
            },
            onChanged: (v) => controller.code(v as String, receipt.code!.type),
          ),
      ],
    );
  }
}
