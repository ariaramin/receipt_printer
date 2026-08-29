import 'dart:convert';

import 'package:dart_style/dart_style.dart';
import 'package:receipt_printer/receipt_printer.dart';

import 'gallery_config.dart';

String dartString(String value) => jsonEncode(value).replaceAll(r'$', r'\$');

/// Only public package expressions, emitted in stable order.
abstract final class GalleryApi {
  static String generate(GalleryConfig c) {
    final p = 'ReceiptPrinterPreset.${c.preset.id}';
    final o = c.overrides;
    bool has(String k) => o.containsKey(k);
    String col(String key) => 'Color(0xFF${c.s(key)})';
    final shell = <String>[
      if (has('shape')) 'shape: ReceiptPrinterShape.${c.s('shape')}',
      if (has('accentColor')) 'completeColor: ${col('accentColor')}',
      for (final key in [
        'machineColor',
        'accentColor',
        'surfaceColor',
        'screenColor',
        'screenTextColor',
      ])
        if (has(key)) '$key: ${col(key)}',
      for (final key in [
        'radius',
        'depth',
        'screenRadius',
        'texture',
        'showControls',
        'showStatusIndicator',
        'showStatusText',
        'showScreen',
        'slotInset',
        'slotHeight',
        'slotRadius',
      ])
        if (has(key)) '$key: ${c.value(key)}',
      if (has('brand')) 'brand: ${dartString(c.shell.brand)}',
      if (has('shellShadow')) 'shadows: const []',
      if (has('paperWidth')) ...[
        'width: ${c.shell.width}',
        'outputWidthFactor: ${c.shell.outputWidthFactor}',
        'outputInset: 0',
      ],
    ];
    final shadow = <String>[
      for (final key in ['opacity', 'blurRadius', 'spreadRadius'])
        if (has(key)) '$key: ${c.value(key)}',
      if (has('shadowX') || has('shadowY'))
        'offset: Offset(${c.shadow.offset.dx}, ${c.shadow.offset.dy})',
    ];
    var shadowBase = c.s('paperShadow') == 'preset'
        ? '$p.paper.shadow'
        : 'ReceiptPaperShadowStyle.presets[${dartString(c.s('paperShadow'))}]!';
    if (shadow.isNotEmpty) {
      shadowBase = '$shadowBase.copyWith(${shadow.join(',')})';
    }
    final paper = <String>[
      for (final key in ['topEdge', 'bottomEdge'])
        if (has(key))
          '$key: ReceiptPaperEdge.presets[${dartString(c.s(key))}]!',
      if (has('heightMode'))
        'heightMode: ReceiptPaperHeightMode.${c.s('heightMode')}',
      for (final key in ['height', 'textureStrength'])
        if (has(key)) '$key: ${c.value(key)}',
      if (has('paperShadow') || shadow.isNotEmpty) 'shadow: $shadowBase',
    ];
    final font = switch (c.s('typography')) {
      'mono' => 'packages/receipt_printer/ReceiptMono',
      'clean' => 'packages/receipt_printer/ReceiptSans',
      'editorial' => 'serif',
      _ => null,
    };
    final theme = <String>[
      if (has('backgroundColor')) 'backgroundColor: ${col('backgroundColor')}',
      if (font != null || has('fontSize'))
        'bodyStyle: $p.theme.bodyStyle.copyWith(${[if (font != null) 'fontFamily: ${dartString(font)}', if (has('fontSize')) "fontSize: ${c.n('fontSize')}"].join(',')})',
      if (font != null || has('titleSize'))
        'titleStyle: $p.theme.titleStyle.copyWith(${[if (font != null) 'fontFamily: ${dartString(font)}', if (has('titleSize')) "fontSize: ${c.n('titleSize')}"].join(',')})',
      if (has('density')) 'itemSpacing: ${c.theme.itemSpacing}',
      if (has('alignment')) 'headerAlignment: TextAlign.${c.s('alignment')}',
      if (has('sectionSpacing')) 'sectionSpacing: ${c.n('sectionSpacing')}',
      if (has('dividerStyle'))
        'dividerStyle: ReceiptDividerStyle.${c.s('dividerStyle')}',
      if (has('emphasis'))
        'totalStyle: $p.theme.totalStyle.copyWith(fontWeight: FontWeight.w400)',
      if (has('paperBorder'))
        'border: Border.all(color: $p.theme.dividerColor)',
    ];
    final ripBase = c.s('physics') == 'preset'
        ? '$p.rip'
        : 'ReceiptRipConfig.presets[${dartString(c.s('physics'))}]!';
    final rip = <String>[
      if (has('ripEnabled')) 'enabled: ${c.b('ripEnabled')}',
      if (has('ripDirection'))
        'direction: ReceiptRipDirection.${c.s('ripDirection')}',
      if (has('grabArea'))
        'grabArea: const ReceiptGrabArea.${c.s('grabArea')}()',
      if (has('threshold'))
        'physics: $ripBase.physics.copyWith(threshold: ${c.rip.physics.threshold}, maxPull: ${c.rip.physics.maxPull})',
      if (has('backgroundColor')) 'paperColor: ${col('backgroundColor')}',
    ];
    final audio = <String>[
      if (c.b('sound')) 'enabled: true',
      if (has('volume')) 'volume: ${c.n('volume')}',
      if (c.soundAsset.isNotEmpty)
        'sound: ReceiptSound.asset(${dartString(c.soundAsset)})',
    ];
    final expression =
        '''ReceiptPrinter(
      preset: $p,
      ${shell.isEmpty ? '' : 'style: $p.shell.copyWith(${shell.join(',')}),'}
      ${has('panelWidget') ? 'panel: ${_panel(c)},' : ''}
      ${paper.isEmpty ? '' : 'paper: $p.paper.copyWith(${paper.join(',')}),'}
      ${theme.isEmpty ? '' : 'receiptTheme: $p.theme.copyWith(${theme.join(',')}),'}
      ${rip.isEmpty && !has('physics') ? '' : 'interaction: $ripBase${rip.isEmpty ? '' : '.copyWith(${rip.join(',')})'},'}
      ${!has('confetti') ? '' : 'confetti: ReceiptConfettiConfig(${c.confetti.enabled ? 'enabled: true, particleCount: ${c.confetti.particleCount}' : ''}),'}
      ${audio.isEmpty ? '' : 'audio: ReceiptAudioConfig(${audio.join(',')}),'}
      ${c.b('rtl') ? 'textDirection: TextDirection.rtl,' : ''}
      child: ReceiptView(
        receipt: ${_receipt(c, p)},
        ${c.receipt.items.isEmpty && c.receipt.totals.isEmpty ? '' : "formatter: ReceiptFormatter(currency: 'USD'),"}
      ),
    )''';
    final formatted =
        DartFormatter(
          languageVersion: DartFormatter.latestLanguageVersion,
        ).format(
          'final printer = ${expression.split('\n').where((line) => line.trim().isNotEmpty).join('\n')};',
        );
    return formatted
        .substring('final printer = '.length)
        .trimRight()
        .replaceFirst(RegExp(r';$'), '');
  }

  static String _panel(GalleryConfig c) {
    final style = c.shell;
    final ink =
        'Color(0x${style.screenTextColor.toARGB32().toRadixString(16)})';
    final fill = 'Color(0x${style.screenColor.toARGB32().toRadixString(16)})';
    final font = dartString(style.fontFamily ?? 'monospace');
    String label(
      String value,
      int size,
      int weight, {
      double? spacing,
      bool muted = false,
    }) =>
        "Text(${dartString(value)}, style: TextStyle(fontFamily: $font, fontSize: $size, fontWeight: FontWeight.w$weight, color: $ink${muted ? '.withValues(alpha: .7)' : ''}${spacing == null ? '' : ', letterSpacing: $spacing'}))";
    String dot(int size, String color) =>
        'Container(width: $size, height: $size, decoration: const BoxDecoration(color: Color($color), shape: BoxShape.circle))';
    return switch (c.s('panelWidget')) {
      'batteryWifi' =>
        '''Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(color: $fill,
          borderRadius: BorderRadius.circular(${style.screenRadius}),
          border: Border.all(color: const Color(0x66000000))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.wifi_rounded, size: 14, color: $ink),
            const SizedBox(width: 4), ${label('POS-ONLINE', 10, 700, spacing: .5)},
          ]),
          Row(mainAxisSize: MainAxisSize.min, children: [
            ${label('98%', 10, 700)}, const SizedBox(width: 3),
            Icon(Icons.battery_5_bar_rounded, size: 14, color: $ink),
          ]),
        ]))''',
      'orderCounter' =>
        '''Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: $fill,
          borderRadius: BorderRadius.circular(${style.screenRadius}),
          border: Border.all(color: const Color(0x66000000))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            ${dot(8, '0xff22c55e')}, const SizedBox(width: 6),
            ${label('ORDER #402', 12, 800, spacing: 1)},
          ]),
          ${label('LIVE QUEUE', 9, 600, spacing: .8, muted: true)},
        ]))''',
      'minimalChip' =>
        '''Center(child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: $fill, borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x44000000))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          ${dot(6, '0xff0284c7')}, const SizedBox(width: 5),
          ${label('READY', 9, 700, spacing: 1)},
        ])))''',
      'none' => 'const SizedBox.shrink()',
      _ => 'null',
    };
  }

  static String _receipt(GalleryConfig c, String p) {
    final r = c.receipt, base = c.preset.receipt;
    if (r == base) return '$p.receipt';
    final fields = <String>[
      if (r.title != base.title) 'title: ${dartString(r.title ?? '')}',
      if (r.subtitle != base.subtitle)
        'subtitle: ${dartString(r.subtitle ?? '')}',
      if (r.footer != base.footer) 'footer: ${dartString(r.footer ?? '')}',
      if (!_same(r.items, base.items))
        'items: [${r.items.map((i) => 'ReceiptItem(title: ${dartString(i.title)}, unitPrice: ${i.unitPrice}${i.quantityMillis == 1000 ? '' : ', quantityMillis: ${i.quantityMillis}'}${i.description == null ? '' : ', description: ${dartString(i.description!)}'}${i.semanticLabel == null ? '' : ', semanticLabel: ${dartString(i.semanticLabel!)}'})').join(',')} ]',
      if (!_same(r.totals, base.totals))
        'totals: [${r.totals.map((t) => 'ReceiptTotal(label: ${dartString(t.label)}, amount: ${t.amount}${t.emphasized ? ', emphasized: true' : ''}${t.displayValue == null ? '' : ', displayValue: ${dartString(t.displayValue!)}'})').join(',')}]',
      if (!_same(r.metadata, base.metadata))
        'metadata: [${r.metadata.map(_row).join(',')}]',
      if (!_same(r.sections, base.sections))
        'sections: [${r.sections.map((s) => 'ReceiptSection(${s.title == null ? '' : 'title: ${dartString(s.title!)},'} rows: [${s.rows.map(_row).join(',')}])').join(',')}]',
      if (r.code != base.code)
        r.code == null
            ? 'clearCode: true'
            : 'code: ReceiptCode(data: ${dartString(r.code!.data)}${r.code!.type == ReceiptCodeType.qr ? '' : ', type: ReceiptCodeType.barcode'})',
    ];
    return '$p.receipt.copyWith(${fields.join(',')})';
  }

  static bool _same(List<Object> a, List<Object> b) =>
      a.length == b.length &&
      List.generate(a.length, (i) => a[i] == b[i]).every((same) => same);
  static String _row(ReceiptMetadata r) =>
      'ReceiptMetadata(label: ${dartString(r.label)}, value: ${dartString(r.value)})';
}
