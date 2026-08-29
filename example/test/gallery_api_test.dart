import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';
import 'package:receipt_printer_example/gallery/gallery_api.dart';
import 'package:receipt_printer_example/gallery/gallery_config.dart';
import 'package:receipt_printer_example/gallery/gallery_fields.dart';
import 'package:receipt_printer_example/gallery/gallery_field.dart';

void main() {
  test('every control exports deterministic, compilable public API with pixel parity', () async {
    final dir = Directory('.dart_tool/gallery_generated')
      ..createSync(recursive: true);
    final configs = <(String, GalleryConfig, String)>[];
    for (final preset in ReceiptPrinterPreset.all) {
      configs.add((
        preset.id,
        GalleryConfig(preset: preset),
        'GalleryConfig(preset: ReceiptPrinterPreset.${preset.id})',
      ));
    }
    for (final f in fieldsByKey.values) {
      final Object value = switch (f.kind) {
        GalleryFieldKind.color => 'C0D1E2',
        GalleryFieldKind.toggle =>
          !(f.initial(ReceiptPrinterPreset.classicThermal) as bool),
        GalleryFieldKind.number => f.max,
        GalleryFieldKind.choice => f.options.keys.last,
      };
      final literal = value is String ? dartString(value) : '$value';
      configs.add((
        f.key,
        GalleryConfig().edit(f.key, value),
        'GalleryConfig().edit(${dartString(f.key)}, $literal)',
      ));
    }
    for (final panel in ['batteryWifi', 'orderCounter', 'minimalChip']) {
      configs.add((
        'panel-$panel',
        GalleryConfig()
            .edit('panelWidget', panel)
            .edit('screenColor', '334455'),
        'GalleryConfig().edit("panelWidget", "$panel").edit("screenColor", "334455")',
      ));
    }
    const overrides = {
      'paperShadow': 'floating',
      'opacity': .4,
      'shadowX': -8.0,
      'physics': 'snappy',
      'threshold': 180.0,
      'typography': 'clean',
      'fontSize': 16.0,
      'paperWidth': 220.0,
      'machineColor': '224466',
      'bottomEdge': 'ticket',
    };
    configs.add((
      'combined',
      GalleryConfig(overrides: overrides),
      "GalleryConfig(overrides: const {'paperShadow':'floating','opacity':.4,'shadowX':-8.0,'physics':'snappy','threshold':180.0,'typography':'clean','fontSize':16.0,'paperWidth':220.0,'machineColor':'224466','bottomEdge':'ticket'})",
    ));
    final edited = GalleryConfig(preset: ReceiptPrinterPreset.cinemaTicket)
        .withReceipt(
          ReceiptPrinterPreset.cinemaTicket.receipt.copyWith(
            title: 'Dollar \$ and quotes " \'\nnext line',
            sections: [
              ReceiptSection(
                title: 'YOUR SCREENING',
                rows: const [ReceiptMetadata(label: 'SEAT', value: 'A12')],
              ),
            ],
            code: ReceiptCode(
              data: 'NEW-TICKET',
              type: ReceiptCodeType.barcode,
            ),
          ),
        );
    configs.add((
      'content',
      edited,
      'GalleryConfig(preset: ReceiptPrinterPreset.cinemaTicket).withReceipt(ReceiptPrinterPreset.cinemaTicket.receipt.copyWith(title: ${dartString(edited.receipt.title!)}, sections: [ReceiptSection(title: "YOUR SCREENING", rows: const [ReceiptMetadata(label: "SEAT", value: "A12")])], code: ReceiptCode(data: "NEW-TICKET", type: ReceiptCodeType.barcode)))',
    ));
    final declarations = StringBuffer();
    final cases = StringBuffer();
    for (var i = 0; i < configs.length; i++) {
      final (name, c, source) = configs[i];
      final api = GalleryApi.generate(c);
      expect(api, GalleryApi.generate(c));
      for (final forbidden in [
        'main(',
        'CustomPainter',
        'import ',
        'Studio',
        'MaterialApp',
        'class ',
      ]) {
        expect(api, isNot(contains(forbidden)), reason: name);
      }
      declarations.writeln('Widget output$i() => $api;');
      cases.writeln('(${dartString(name)}, $source, output$i()),');
    }
    await File('${dir.path}/parity_test.dart').writeAsString('''
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';
import 'package:receipt_printer_example/gallery/gallery_config.dart';
import 'package:receipt_printer_example/gallery/gallery_controller.dart';
import 'package:receipt_printer_example/gallery/widgets/gallery_printer.dart';
$declarations
void main() {
  testWidgets('all exported APIs reproduce preview pixels', (tester) async {
    await tester.runAsync(() async {
      for (final font in {'ReceiptMono': 'RobotoMono.ttf', 'ReceiptSans': 'Vazirmatn-Regular.ttf'}.entries) {
        final loader = FontLoader('packages/receipt_printer/\${font.key}')
          ..addFont(rootBundle.load('packages/receipt_printer/assets/fonts/\${font.value}'));
        await loader.load();
      }
    });
    await tester.binding.setSurfaceSize(const Size(600, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<Uint8List> capture(Widget child) async {
      final key = GlobalKey();
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(
        child: RepaintBoundary(key: key, child: Center(child: child))))));
      await tester.pumpAndSettle();
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return (await tester.runAsync(() async {
        final image = await boundary.toImage();
        try { return (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List(); }
        finally { image.dispose(); }
      }))!;
    }
    for (final entry in [$cases]) {
      final c = entry.\$2;
      final controller = GalleryController()..config = c;
      final live = await capture(GalleryPrinter(controller: controller));
      final generated = await capture(entry.\$3);
      controller.dispose();
      expect(listEquals(live, generated), isTrue, reason: entry.\$1);
      expect(tester.takeException(), isNull);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
''');
    final analysis = await Process.run('dart', ['analyze', dir.path]);
    expect(
      analysis.exitCode,
      0,
      reason: '${analysis.stdout}\n${analysis.stderr}',
    );
  }, timeout: const Timeout(Duration(minutes: 2)));
}
