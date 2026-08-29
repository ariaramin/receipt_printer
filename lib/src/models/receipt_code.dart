import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/foundation.dart';

/// A scannable code, with a bounded payload validated before rendering.
@immutable
final class ReceiptCode {
  ReceiptCode({required this.data, this.type = ReceiptCodeType.qr}) {
    if (data.length > 1024 || !encoder.isValid(data)) {
      throw const FormatException('Invalid or oversized code payload.');
    }
  }
  final String data;
  final ReceiptCodeType type;
  Barcode get encoder =>
      type == ReceiptCodeType.qr ? Barcode.qrCode() : Barcode.code128();
  @override
  bool operator ==(Object other) =>
      other is ReceiptCode && data == other.data && type == other.type;
  @override
  int get hashCode => Object.hash(data, type);
}

enum ReceiptCodeType { qr, barcode }
