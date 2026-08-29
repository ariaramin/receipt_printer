import 'package:flutter/foundation.dart';

import 'validation.dart';

/// A caller-labelled summary row, including subtotal, tax, fees, discounts, and final totals.
@immutable
final class ReceiptTotal {
  /// Creates a summary total row.
  ///
  /// [label] is the required row name (e.g. "TAX (8%)", "DISCOUNT", "TOTAL").
  /// [amount] is the signed minor unit amount (discounts are typically negative).
  /// [emphasized] controls bold typography and a heavier separating rule.
  /// [displayValue] is an optional custom string override (e.g. "FREE" or "INCLUDED").
  ReceiptTotal({
    required this.label,
    required this.amount,
    this.emphasized = false,
    this.displayValue,
  }) {
    checkLabel(label, 'label');
    checkInteger(amount, 'amount');
  }

  /// Localized label supplied by the application.
  final String label;

  /// Signed minor units. A discount is normally negative.
  final int amount;

  /// Whether this row uses prominent typography and heavy separator line.
  final bool emphasized;

  /// Optional display override, for example a localized word for "FREE".
  final String? displayValue;

  /// Returns a copy of this total row with the given fields replaced.
  ReceiptTotal copyWith({
    String? label,
    int? amount,
    bool? emphasized,
    String? displayValue,
  }) => ReceiptTotal(
    label: label ?? this.label,
    amount: amount ?? this.amount,
    emphasized: emphasized ?? this.emphasized,
    displayValue: displayValue ?? this.displayValue,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptTotal &&
          runtimeType == other.runtimeType &&
          label == other.label &&
          amount == other.amount &&
          emphasized == other.emphasized &&
          displayValue == other.displayValue;

  @override
  int get hashCode => Object.hash(label, amount, emphasized, displayValue);

  @override
  String toString() =>
      'ReceiptTotal(label: $label, amount: $amount, emphasized: $emphasized)';
}
