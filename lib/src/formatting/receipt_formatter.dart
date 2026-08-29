import 'package:flutter/foundation.dart';

import '../models/validation.dart';

/// Placement of a currency label relative to the numeric value.
enum ReceiptCurrencyPosition {
  /// Places the currency label before the amount (e.g. "$4.50").
  prefix,

  /// Places the currency label after the amount (e.g. "4.50 USD", "4.50 €").
  suffix,
}

/// Dependency-free exact money and quantity formatting for receipts.
///
/// Formats integer minor-unit amounts and exact thousandth quantities
/// without converting through floating-point numbers.
@immutable
class ReceiptFormatter {
  /// Creates a [ReceiptFormatter].
  ///
  /// [currency] is the optional currency symbol or code (e.g. "$", "USD", "EUR").
  /// [decimalDigits] defines the minor-unit scale from 0 to 6 (default is 2).
  /// [groupSeparator] is the thousand separator delimiter (default is ",").
  /// [decimalSeparator] is the fraction delimiter (default is ".").
  /// [currencyPosition] determines prefix or suffix placement.
  /// [currencySpacing] is the spacing character between currency and number.
  /// [persianDigits] converts ASCII 0-9 into Persian digits ۰-۹.
  ReceiptFormatter({
    this.currency = '',
    this.decimalDigits = 2,
    this.groupSeparator = ',',
    this.decimalSeparator = '.',
    this.currencyPosition = ReceiptCurrencyPosition.suffix,
    this.currencySpacing = '\u00a0',
    this.persianDigits = false,
  }) {
    if (decimalDigits < 0 || decimalDigits > 6) {
      throw ArgumentError.value(decimalDigits, 'decimalDigits', 'Use 0 to 6');
    }
  }

  /// Opt-in Persian digits and Toman currency label with Persian separators.
  ReceiptFormatter.persian({
    String currency = '\u062a\u0648\u0645\u0627\u0646',
    int decimalDigits = 0,
  }) : this(
         currency: currency,
         decimalDigits: decimalDigits,
         groupSeparator: '\u066c',
         decimalSeparator: '\u066b',
         persianDigits: true,
       );

  /// Currency label; no currency exchange or conversion is performed.
  final String currency;

  /// Number of decimal places represented by minor units (e.g. 2 for cents).
  final int decimalDigits;

  /// Group delimiter; empty string disables grouping.
  final String groupSeparator;

  /// Fraction delimiter separating integer and fractional parts.
  final String decimalSeparator;

  /// Prefix or suffix placement of the currency symbol.
  final ReceiptCurrencyPosition currencyPosition;

  /// Gap between currency and number, nonbreaking space by default.
  final String currencySpacing;

  /// Whether ASCII digits (0-9) are replaced by Persian digits (۰-۹).
  final bool persianDigits;

  /// Formats signed minor units without converting through floating point.
  String money(int minorUnits) {
    checkInteger(minorUnits, 'minorUnits');
    final number = _fixed(minorUnits.abs(), decimalDigits);
    final value = currency.isEmpty
        ? number
        : switch (currencyPosition) {
            ReceiptCurrencyPosition.prefix =>
              '$currency$currencySpacing$number',
            ReceiptCurrencyPosition.suffix =>
              '$number$currencySpacing$currency',
          };
    return '${minorUnits < 0 ? '-' : ''}$value';
  }

  /// Formats exact thousandths, omitting insignificant fractional zeros.
  String quantity(int millis) {
    checkInteger(millis, 'millis', min: 0);
    return _fixed(millis, 3, trim: true);
  }

  /// Localizable quantity/unit-price description used by default item rows.
  String itemDetail(int quantityMillis, int unitPrice) =>
      '${quantity(quantityMillis)} × ${money(unitPrice)}';

  /// Returns a copy of this formatter with the given fields replaced.
  ReceiptFormatter copyWith({
    String? currency,
    int? decimalDigits,
    String? groupSeparator,
    String? decimalSeparator,
    ReceiptCurrencyPosition? currencyPosition,
    String? currencySpacing,
    bool? persianDigits,
  }) => ReceiptFormatter(
    currency: currency ?? this.currency,
    decimalDigits: decimalDigits ?? this.decimalDigits,
    groupSeparator: groupSeparator ?? this.groupSeparator,
    decimalSeparator: decimalSeparator ?? this.decimalSeparator,
    currencyPosition: currencyPosition ?? this.currencyPosition,
    currencySpacing: currencySpacing ?? this.currencySpacing,
    persianDigits: persianDigits ?? this.persianDigits,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptFormatter &&
          runtimeType == other.runtimeType &&
          currency == other.currency &&
          decimalDigits == other.decimalDigits &&
          groupSeparator == other.groupSeparator &&
          decimalSeparator == other.decimalSeparator &&
          currencyPosition == other.currencyPosition &&
          currencySpacing == other.currencySpacing &&
          persianDigits == other.persianDigits;

  @override
  int get hashCode => Object.hash(
    currency,
    decimalDigits,
    groupSeparator,
    decimalSeparator,
    currencyPosition,
    currencySpacing,
    persianDigits,
  );

  @override
  String toString() =>
      'ReceiptFormatter(currency: $currency, decimals: $decimalDigits, position: $currencyPosition)';

  String _fixed(int value, int digits, {bool trim = false}) {
    final raw = value.toString().padLeft(digits + 1, '0');
    final whole = raw
        .substring(0, raw.length - digits)
        .replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => groupSeparator,
        );
    var fraction = digits == 0 ? '' : raw.substring(raw.length - digits);
    if (trim) {
      fraction = fraction.replaceFirst(RegExp(r'0+$'), '');
    }
    final result =
        '$whole${fraction.isEmpty ? '' : '$decimalSeparator$fraction'}';
    return persianDigits
        ? result.replaceAllMapped(
            RegExp('[0-9]'),
            (match) =>
                '\u06f0\u06f1\u06f2\u06f3\u06f4\u06f5\u06f6\u06f7\u06f8\u06f9'[int.parse(
                  match[0]!,
                )],
          )
        : result;
  }
}
