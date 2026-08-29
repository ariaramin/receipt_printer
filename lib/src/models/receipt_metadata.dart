import 'package:flutter/foundation.dart';

/// An application-formatted key/value row; multiline values are supported.
@immutable
final class ReceiptMetadata {
  /// Creates a metadata row without interpreting its strings.
  ///
  /// [label] is the field title (e.g. "Order ID", "Date", "Cashier").
  /// [value] is the formatted content string (e.g. "#4029", "Oct 24, 2026", "Alex").
  const ReceiptMetadata({required this.label, required this.value});

  /// Localized field name.
  final String label;

  /// Already formatted value, such as an order ID or date.
  final String value;

  /// Returns a copy of this metadata with the given fields replaced.
  ReceiptMetadata copyWith({String? label, String? value}) =>
      ReceiptMetadata(label: label ?? this.label, value: value ?? this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptMetadata &&
          runtimeType == other.runtimeType &&
          label == other.label &&
          value == other.value;

  @override
  int get hashCode => Object.hash(label, value);

  @override
  String toString() => 'ReceiptMetadata(label: $label, value: $value)';
}
