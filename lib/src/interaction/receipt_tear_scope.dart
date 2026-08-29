import 'package:flutter/widgets.dart';

import 'receipt_rip_config.dart';

/// Internal contour override; does not mutate the receipt's saved paper style.
class ReceiptTearScope extends InheritedWidget {
  const ReceiptTearScope({
    required this.config,
    required this.separated,
    required super.child,
    super.key,
  });
  final ReceiptRipConfig config;
  final bool separated;
  static ReceiptTearScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReceiptTearScope>();
  @override
  bool updateShouldNotify(ReceiptTearScope oldWidget) =>
      config != oldWidget.config || separated != oldWidget.separated;
}
