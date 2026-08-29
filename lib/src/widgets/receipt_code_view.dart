import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';

import '../models/receipt_code.dart';

/// Encodes actual QR or Code 128 data, including a quiet zone.
class ReceiptCodeView extends StatelessWidget {
  const ReceiptCodeView({required this.code, super.key});
  final ReceiptCode code;
  @override
  Widget build(BuildContext context) => Semantics(
    label: '${code.type.name}: ${code.data}',
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          padding: const EdgeInsets.all(12),
          color: Colors.white,
          child: BarcodeWidget(
            barcode: code.encoder,
            data: code.data,
            width: code.type == ReceiptCodeType.qr ? 88 : 180,
            height: code.type == ReceiptCodeType.qr ? 88 : 42,
            drawText: false,
            color: Colors.black,
          ),
        ),
      ),
    ),
  );
}
