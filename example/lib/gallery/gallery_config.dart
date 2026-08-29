import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:receipt_printer/receipt_printer.dart';

import 'gallery_fields.dart';

@immutable
final class GalleryConfig {
  GalleryConfig({
    this.preset = ReceiptPrinterPreset.classicThermal,
    Map<String, Object> overrides = const {},
    Receipt? receipt,
    this.soundAsset = '',
  }) : overrides = Map.unmodifiable(overrides),
       receipt = receipt ?? preset.receipt;
  final ReceiptPrinterPreset preset;
  final Map<String, Object> overrides;
  final Receipt receipt;
  final String soundAsset;
  Object value(String key) => overrides[key] ?? defaultValue(key);
  Object defaultValue(String key) {
    if ([
      'opacity',
      'blurRadius',
      'spreadRadius',
      'shadowX',
      'shadowY',
    ].contains(key)) {
      final selected = overrides['paperShadow'];
      final shadow = selected == null
          ? preset.paper.shadow
          : ReceiptPaperShadowStyle.presets[selected]!;
      return switch (key) {
        'opacity' => shadow.opacity,
        'blurRadius' => shadow.blurRadius,
        'spreadRadius' => shadow.spreadRadius,
        'shadowX' => shadow.offset.dx,
        _ => shadow.offset.dy,
      };
    }
    if (key == 'threshold' && overrides.containsKey('physics')) {
      return ReceiptRipConfig.presets[overrides['physics']]!.physics.threshold;
    }
    return fieldsByKey[key]!.initial(preset);
  }

  double n(String key) => (value(key) as num).toDouble();
  bool b(String key) => value(key) as bool;
  String s(String key) => value(key) as String;
  Color color(String key) => Color(0xff000000 | int.parse(s(key), radix: 16));
  GalleryConfig edit(String key, Object value) {
    final field = fieldsByKey[key]!;
    final error = field.validate(value);
    if (error != null) throw FormatException(error);
    if (value is String && field.kind.name == 'color') {
      value = value.toUpperCase();
    }
    final next = {...overrides, key: value};
    if (defaultValue(key) == value) next.remove(key);
    return GalleryConfig(
      preset: preset,
      overrides: next,
      receipt: receipt,
      soundAsset: soundAsset,
    );
  }

  GalleryConfig withReceipt(Receipt value) => GalleryConfig(
    preset: preset,
    overrides: overrides,
    receipt: value,
    soundAsset: soundAsset,
  );
  GalleryConfig withSound(String value) => GalleryConfig(
    preset: preset,
    overrides: overrides,
    receipt: receipt,
    soundAsset: value,
  );

  ReceiptPrinterStyle get shell {
    final base = preset.shell;
    final width =
        n('paperWidth') +
        base.width * (1 - base.outputWidthFactor) +
        base.outputInset * 2;
    return base.copyWith(
      width: width,
      outputWidthFactor: n('paperWidth') / width,
      outputInset: 0,
      shape: overrides.containsKey('shape')
          ? ReceiptPrinterShape.values.byName(s('shape'))
          : base.shape,
      machineColor: color('machineColor'),
      accentColor: color('accentColor'),
      completeColor: overrides.containsKey('accentColor')
          ? color('accentColor')
          : base.completeColor,
      surfaceColor: color('surfaceColor'),
      screenColor: color('screenColor'),
      screenTextColor: color('screenTextColor'),
      radius: n('radius'),
      depth: n('depth'),
      brand: switch (s('brand')) {
        'none' => '',
        'flutter' => 'FLUTTER / POS',
        'thermal' => 'THERMAL / 80',
        'kiosk' => 'KIOSK / 58',
        'expo' => 'EXPO / CHEF',
        _ => base.brand,
      },
      texture: b('texture'),
      shadows: b('shellShadow') ? base.shadows : const [],
      showControls: b('showControls'),
      showStatusIndicator: b('showStatusIndicator'),
      showStatusText: b('showStatusText'),
      showScreen: b('showScreen'),
      screenRadius: n('screenRadius'),
      slotInset: n('slotInset'),
      slotHeight: n('slotHeight'),
      slotRadius: n('slotRadius'),
    );
  }

  ReceiptPaperShadowStyle get shadow {
    final base = s('paperShadow') == 'preset'
        ? preset.paper.shadow
        : ReceiptPaperShadowStyle.presets[s('paperShadow')]!;
    return base.copyWith(
      opacity: overrides.containsKey('opacity') ? n('opacity') : null,
      blurRadius: overrides.containsKey('blurRadius') ? n('blurRadius') : null,
      spreadRadius: overrides.containsKey('spreadRadius')
          ? n('spreadRadius')
          : null,
      offset: Offset(
        overrides.containsKey('shadowX') ? n('shadowX') : base.offset.dx,
        overrides.containsKey('shadowY') ? n('shadowY') : base.offset.dy,
      ),
    );
  }

  ReceiptPaperStyle get paper => preset.paper.copyWith(
    heightMode: ReceiptPaperHeightMode.values.byName(s('heightMode')),
    height: n('height'),
    bottomEdge: overrides.containsKey('bottomEdge')
        ? ReceiptPaperEdge.presets[s('bottomEdge')]!
        : preset.paper.bottomEdge,
    topEdge: overrides.containsKey('topEdge')
        ? ReceiptPaperEdge.presets[s('topEdge')]!
        : preset.paper.topEdge,
    textureStrength: n('textureStrength'),
    shadow: shadow,
  );
  ReceiptThemeData get theme {
    final base = preset.theme;
    final font = switch (s('typography')) {
      'mono' => 'packages/receipt_printer/ReceiptMono',
      'clean' => 'packages/receipt_printer/ReceiptSans',
      'editorial' => 'serif',
      _ => null,
    };
    return base.copyWith(
      backgroundColor: color('backgroundColor'),
      bodyStyle: base.bodyStyle.copyWith(
        fontFamily: font,
        fontSize: n('fontSize'),
      ),
      titleStyle: base.titleStyle.copyWith(
        fontFamily: font,
        fontSize: n('titleSize'),
      ),
      itemSpacing: switch (s('density')) {
        'compact' => 6,
        'airy' => 18,
        _ => base.itemSpacing,
      },
      sectionSpacing: n('sectionSpacing'),
      headerAlignment: TextAlign.values.byName(s('alignment')),
      dividerStyle: ReceiptDividerStyle.values.byName(s('dividerStyle')),
      totalStyle: base.totalStyle.copyWith(
        fontWeight: b('emphasis') ? FontWeight.w800 : FontWeight.w400,
      ),
      border: b('paperBorder')
          ? Border.all(color: base.dividerColor)
          : const Border(),
    );
  }

  ReceiptRipConfig get rip {
    final base = s('physics') == 'preset'
        ? preset.rip
        : ReceiptRipConfig.presets[s('physics')]!;
    final threshold = overrides.containsKey('threshold')
        ? n('threshold')
        : base.physics.threshold;
    final direction = overrides.containsKey('ripDirection')
        ? ReceiptRipDirection.values.byName(s('ripDirection'))
        : base.direction;
    final grabArea = overrides.containsKey('grabArea')
        ? ReceiptGrabArea.presets[s('grabArea')] ??
              const ReceiptGrabArea.bottom()
        : base.grabArea;
    return base.copyWith(
      enabled: b('ripEnabled'),
      direction: direction,
      grabArea: grabArea,
      paperColor: color('backgroundColor'),
      physics: base.physics.copyWith(
        threshold: threshold,
        maxPull: overrides.containsKey('threshold')
            ? math.max(threshold + 24, base.physics.maxPull)
            : base.physics.maxPull,
      ),
    );
  }

  ReceiptConfettiConfig get confetti => switch (s('confetti')) {
    'off' => const ReceiptConfettiConfig(),
    'subtle' => const ReceiptConfettiConfig(enabled: true, particleCount: 12),
    'celebration' => const ReceiptConfettiConfig(
      enabled: true,
      particleCount: 64,
    ),
    _ => preset.confetti,
  };
  ReceiptAudioConfig get audio => ReceiptAudioConfig(
    enabled: b('sound'),
    volume: n('volume'),
    sound: soundAsset.isEmpty ? null : ReceiptSound.asset(soundAsset),
  );
}
