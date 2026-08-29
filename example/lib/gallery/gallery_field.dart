import 'package:receipt_printer/receipt_printer.dart';

enum GalleryFieldKind { color, number, toggle, choice }

/// A control's label, legal values and package-default lookup.
final class GalleryField {
  const GalleryField(
    this.key,
    this.label,
    this.kind,
    this.initial, {
    this.min = 0,
    this.max = 100,
    this.options = const {},
    this.advanced = false,
  });
  final String key, label;
  final GalleryFieldKind kind;
  final Object Function(ReceiptPrinterPreset) initial;
  final double min, max;
  final Map<String, String> options;
  final bool advanced;
  String? validate(Object value) => switch (kind) {
    GalleryFieldKind.color =>
      value is String && RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(value)
          ? null
          : 'Use a six-digit HEX color.',
    GalleryFieldKind.number =>
      value is num && value.isFinite && value >= min && value <= max
          ? null
          : 'Enter a value from $min to $max.',
    GalleryFieldKind.toggle => value is bool ? null : 'Choose on or off.',
    GalleryFieldKind.choice =>
      options.containsKey(value) ? null : 'Choose a listed option.',
  };
}
