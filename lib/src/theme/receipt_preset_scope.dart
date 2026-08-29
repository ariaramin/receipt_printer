import 'package:flutter/widgets.dart';

import 'receipt_paper_style.dart';

class ReceiptPresetScope extends InheritedWidget {
  const ReceiptPresetScope({
    required this.paper,
    required super.child,
    super.key,
  });
  final ReceiptPaperStyle? paper;
  static ReceiptPaperStyle? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReceiptPresetScope>()?.paper;
  @override
  bool updateShouldNotify(ReceiptPresetScope oldWidget) =>
      paper != oldWidget.paper;
}
