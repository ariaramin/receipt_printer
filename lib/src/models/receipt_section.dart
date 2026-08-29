import 'package:flutter/foundation.dart';

import 'receipt_metadata.dart';

/// An optional labelled group of custom key/value rows before totals.
@immutable
final class ReceiptSection {
  /// Creates a [ReceiptSection].
  ///
  /// Snapshots [rows] so caller mutation cannot change the document.
  ReceiptSection({this.title, List<ReceiptMetadata> rows = const []})
    : rows = List.unmodifiable(rows);

  /// Optional section heading (e.g. "Customer Info", "Delivery Details").
  final String? title;

  /// Ordered rows, with caller-owned labels and formatted values.
  final List<ReceiptMetadata> rows;

  /// Returns a copy of this section with the given fields replaced.
  ReceiptSection copyWith({String? title, List<ReceiptMetadata>? rows}) =>
      ReceiptSection(title: title ?? this.title, rows: rows ?? this.rows);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptSection &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          listEquals(rows, other.rows);

  @override
  int get hashCode => Object.hash(title, Object.hashAll(rows));

  @override
  String toString() => 'ReceiptSection(title: $title, rows: ${rows.length})';
}
