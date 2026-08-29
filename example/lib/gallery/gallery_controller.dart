import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receipt_printer/receipt_printer.dart';

import 'gallery_api.dart';
import 'gallery_config.dart';
import 'platform/gallery_platform.dart';

final class GalleryController extends ChangeNotifier {
  GalleryController({GalleryPlatform? platform})
    : platform = platform ?? GalleryPlatform();
  final GalleryPlatform platform;
  GalleryConfig config = GalleryConfig();
  final capture = ReceiptPrinterController();
  final presetsFocus = FocusNode();
  String group = 'Printer', status = 'Grab the lower edge. Give it a pull.';
  bool darkCanvas = false, fit = false, copied = false;
  double zoom = .9;
  int generation = 0;
  bool _disposed = false;
  String? _api;
  String get api => _api ??= GalleryApi.generate(config);
  void emit() {
    if (!_disposed) notifyListeners();
  }

  void message(String value) {
    status = value;
    emit();
  }

  void _changed() {
    _api = null;
    copied = false;
    emit();
  }

  void select(ReceiptPrinterPreset preset) {
    config = GalleryConfig(preset: preset);
    generation++;
    status = 'Grab the lower edge. Give it a pull.';
    _changed();
  }

  void focusPreset(ReceiptPrinterPreset preset) {
    select(preset);
    presetsFocus.requestFocus();
  }

  void reset() => select(config.preset);
  void edit(String key, Object value) {
    try {
      config = config.edit(key, value);
      _changed();
    } on FormatException catch (e) {
      message(e.message);
    }
  }

  void receipt(Receipt value) {
    config = config.withReceipt(value);
    _changed();
  }

  void setGroup(String value) {
    group = value;
    emit();
  }

  void canvas() {
    darkCanvas = !darkCanvas;
    emit();
  }

  void scale(double value) {
    fit = false;
    zoom = value.clamp(.5, 1.5);
    emit();
  }

  void fitCanvas() {
    fit = true;
    zoom = 1;
    emit();
  }

  void title(String value) => receipt(config.receipt.copyWith(title: value));
  void subtitle(String value) =>
      receipt(config.receipt.copyWith(subtitle: value));
  void footer(String value) => receipt(config.receipt.copyWith(footer: value));
  void item(int index, ReceiptItem? value) {
    if (index == config.receipt.items.length && index >= 200) {
      message('The Gallery supports up to 200 items.');
      return;
    }
    final items = [...config.receipt.items];
    if (value == null) {
      items.removeAt(index);
    } else if (index == items.length) {
      items.add(value);
    } else {
      items[index] = value;
    }
    receipt(config.receipt.copyWith(items: items));
  }

  static String? validateAmount(String value, {bool signed = false}) {
    final n = int.tryParse(value);
    final minimum = signed ? -100000000 : 0;
    return n != null && n >= minimum && n <= 100000000
        ? null
        : 'Use $minimum–100000000 minor units.';
  }

  static String? validateQuantity(String value) {
    final n = double.tryParse(value);
    return n != null && n.isFinite && n >= .001 && n <= 1000
        ? null
        : 'Use a quantity from 0.001 to 1000.';
  }

  void itemField(int index, String field, Object value) {
    final current = config.receipt.items[index];
    item(
      index,
      current.copyWith(
        title: field == 'title' ? value as String : null,
        unitPrice: field == 'price' ? value as int : null,
        quantityMillis: field == 'quantity'
            ? (double.parse(value as String) * 1000).round()
            : null,
      ),
    );
  }

  void total(int index, {String? label, int? amount}) {
    final totals = [...config.receipt.totals];
    totals[index] = totals[index].copyWith(label: label, amount: amount);
    receipt(config.receipt.copyWith(totals: totals));
  }

  void sectionTitle(int section, String value) {
    final sections = [...config.receipt.sections];
    sections[section] = sections[section].copyWith(title: value);
    receipt(config.receipt.copyWith(sections: sections));
  }

  void detail(int section, int index, {String? label, String? value}) {
    final r = config.receipt;
    final rows = [...(section < 0 ? r.metadata : r.sections[section].rows)];
    rows[index] = ReceiptMetadata(
      label: label ?? rows[index].label,
      value: value ?? rows[index].value,
    );
    if (section < 0) {
      receipt(r.copyWith(metadata: rows));
      return;
    }
    final sections = [...r.sections];
    sections[section] = sections[section].copyWith(rows: rows);
    receipt(r.copyWith(sections: sections));
  }

  void code(String data, ReceiptCodeType? type) {
    try {
      receipt(
        config.receipt.copyWith(
          code: type == null ? null : ReceiptCode(data: data, type: type),
          clearCode: type == null,
        ),
      );
    } on FormatException catch (e) {
      message(e.message);
    }
  }

  void soundAsset(String value) {
    config = config.withSound(value.trim());
    _changed();
  }

  Future<void> copy() => guard(() async {
    await Clipboard.setData(ClipboardData(text: api));
    copied = true;
    message('Copied');
  });
  Future<void> rip() => guard(() async {
    await capture.ripReceipt();
    message('Torn. Reset the paper to try again.');
  });
  Future<void> resetPaper() => guard(() async {
    await capture.resetReceipt();
    message('Ready for another pull.');
  });
  Future<void> open(String url) => guard(() => platform.openExternal(url));
  Future<void> guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      message('Could not complete the action: $error');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    presetsFocus.dispose();
    capture.dispose();
    super.dispose();
  }
}
