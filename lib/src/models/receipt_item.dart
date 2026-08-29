import 'package:flutter/foundation.dart';

import 'validation.dart';

/// A purchased line with integer minor-unit money and exact thousandths.
///
/// Handles non-negative unit prices, positive fractional quantities, and
/// automatically computes the rounded minor-unit total [amount].
@immutable
final class ReceiptItem {
  /// Creates a [ReceiptItem] and calculates the rounded line [amount].
  ///
  /// [title] is the required product or service description.
  /// [unitPrice] is the non-negative price per single unit in minor units (e.g. 450 for $4.50).
  /// [quantityMillis] is the quantity in thousandths (1000 = 1.0, 1500 = 1.5). Default is 1000.
  /// [description] is an optional secondary detail line.
  /// [semanticLabel] is an optional complete screen-reader announcement for this line.
  ReceiptItem({
    required this.title,
    required this.unitPrice,
    this.quantityMillis = 1000,
    this.description,
    this.semanticLabel,
  }) : amount = _amount(unitPrice, quantityMillis) {
    checkLabel(title, 'title');
  }

  /// Product or service name; wraps cleanly without truncation.
  final String title;

  /// Price per unit in the application's chosen smallest currency unit (minor units).
  final int unitPrice;

  /// Exact quantity in thousandths: 1000 means 1 unit, 1250 means 1.25 units. Must be positive.
  final int quantityMillis;

  /// Optional secondary line or modifier, with line breaks preserved.
  final String? description;

  /// Optional complete screen-reader description for accessibility.
  final String? semanticLabel;

  /// Rounded minor-unit line amount, calculated once during construction using half-up rounding.
  final int amount;

  /// Returns a copy of this item with the given fields replaced.
  ReceiptItem copyWith({
    String? title,
    int? unitPrice,
    int? quantityMillis,
    String? description,
    String? semanticLabel,
  }) => ReceiptItem(
    title: title ?? this.title,
    unitPrice: unitPrice ?? this.unitPrice,
    quantityMillis: quantityMillis ?? this.quantityMillis,
    description: description ?? this.description,
    semanticLabel: semanticLabel ?? this.semanticLabel,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptItem &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          unitPrice == other.unitPrice &&
          quantityMillis == other.quantityMillis &&
          description == other.description &&
          semanticLabel == other.semanticLabel;

  @override
  int get hashCode =>
      Object.hash(title, unitPrice, quantityMillis, description, semanticLabel);

  @override
  String toString() =>
      'ReceiptItem(title: $title, unitPrice: $unitPrice, quantityMillis: $quantityMillis, amount: $amount)';

  static int _amount(int price, int quantity) {
    checkInteger(price, 'unitPrice', min: 0);
    checkInteger(quantity, 'quantityMillis', min: 1);
    return checkedAmount(
      (BigInt.from(price) * BigInt.from(quantity) + BigInt.from(500)) ~/
          BigInt.from(1000),
    );
  }
}
