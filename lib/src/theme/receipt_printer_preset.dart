import 'package:flutter/material.dart';

import '../interaction/receipt_confetti_config.dart';
import '../interaction/receipt_rip_config.dart';
import '../models/receipt.dart';
import 'receipt_paper_style.dart';
import 'receipt_printer_style.dart';
import 'receipt_theme_data.dart';
import 'printer_samples.dart';

/// A physical appearance, receipt style and interaction from one source.
/// These are generic visual objects, not drivers or manufacturer products.
@immutable
class ReceiptPrinterPreset {
  const ReceiptPrinterPreset({
    required this.id,
    required this.name,
    required this.paperWidthMm,
    required this.shell,
    this.personality = '',
    this.paper = const ReceiptPaperStyle(),
    this.paperColor = const Color(0xfffffcf5),
    this.receiptTheme = const ReceiptThemeData(),
    this.rip = const ReceiptRipConfig(enabled: true),
    this.confetti = const ReceiptConfettiConfig(),
  });
  final String id, name, personality;
  final int paperWidthMm;
  final ReceiptPrinterStyle shell;
  final ReceiptPaperStyle paper;
  final Color paperColor;
  final ReceiptThemeData receiptTheme;
  final ReceiptRipConfig rip;
  final ReceiptConfettiConfig confetti;

  /// Fresh immutable sample data; replace any field using Receipt.copyWith.
  Receipt get receipt => printerSample(id);
  ReceiptThemeData get theme => receiptTheme.copyWith(
    backgroundColor: paperColor,
    bodyStyle: receiptTheme.bodyStyle.copyWith(
      fontFamily: switch (receiptTheme.bodyStyle.fontFamily) {
        'monospace' => 'packages/receipt_printer/ReceiptMono',
        null || 'sans-serif' => 'packages/receipt_printer/ReceiptSans',
        final custom => custom,
      },
    ),
  );
  Map<String, Object> toJson() => {'version': 1, 'id': id};
  static ReceiptPrinterPreset fromJson(Map<String, Object?> json) {
    if (json.length != 2 || json['version'] != 1 || json['id'] is! String) {
      throw const FormatException(
        'Expected a version 1 printer preset reference.',
      );
    }
    return byId(json['id']! as String);
  }

  static ReceiptPrinterPreset byId(String id) => all.firstWhere(
    (preset) => preset.id == id,
    orElse: () => throw FormatException('Unknown printer preset: $id'),
  );

  static const classicThermal = ReceiptPrinterPreset(
    id: 'classicThermal',
    name: 'Classic Thermal',
    personality: 'Traditional / everyday',
    paperWidthMm: 80,
    shell: ReceiptPrinterStyle(
      fontFamily: 'packages/receipt_printer/ReceiptSans',
      width: 360,
      shape: ReceiptPrinterShape.classic,
      brand: 'THERMAL / 80',
      headerMinHeight: 38,
      screenMinHeight: 38,
      padding: EdgeInsets.fromLTRB(24, 22, 24, 36),
      depth: 16,
      overlap: 22,
      outputWidthFactor: .84,
      outputInset: 0,
      slotInset: 26,
    ),
    paperColor: Color(0xfffffef9),
    rip: ReceiptRipConfig(enabled: true, paperColor: Color(0xfffffef9)),
    paper: ReceiptPaperStyle(
      bottomEdge: ReceiptPaperEdge(
        shape: ReceiptPaperEdgeShape.fineSerrated,
        depth: 3,
        frequency: 34,
      ),
    ),
  );
  static const modern = ReceiptPrinterPreset(
    id: 'modern',
    name: 'Modern Minimal',
    personality: 'Quiet / considered',
    paperWidthMm: 80,
    shell: ReceiptPrinterStyle(
      fontFamily: 'packages/receipt_printer/ReceiptSans',
      width: 352,
      shape: ReceiptPrinterShape.minimal,
      machineColor: Color(0xffe4e6e0),
      surfaceColor: Color(0xffc3c7bd),
      statusTextColor: Color(0xff343b34),
      brand: 'FORM',
      texture: false,
      showScreen: false,
      showControls: false,
      radius: 16,
      headerMinHeight: 16,
      padding: EdgeInsets.fromLTRB(26, 20, 26, 30),
      overlap: 20,
      slotHeight: 6,
      slotInset: 26,
      outputWidthFactor: .85,
      outputInset: 0,
      depth: 8,
    ),
    paper: ReceiptPaperStyle(
      bottomEdge: ReceiptPaperEdge(
        shape: ReceiptPaperEdgeShape.softTorn,
        depth: 4,
        frequency: 30,
      ),
      shadow: ReceiptPaperShadowStyle(
        opacity: .10,
        blurRadius: 8,
        offset: Offset(0, 3),
      ),
    ),
    receiptTheme: ReceiptThemeData(
      bodyStyle: TextStyle(fontFamily: 'sans-serif', fontSize: 12, height: 1.6),
      titleStyle: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w500,
        letterSpacing: -1,
      ),
      headerAlignment: TextAlign.start,
      footerAlignment: TextAlign.start,
      sectionSpacing: 20,
      dividerStyle: ReceiptDividerStyle.solid,
    ),
    rip: ReceiptRipConfig(
      enabled: true,
      physics: ReceiptRipPhysics(resistance: .9, spring: 180, damping: 24),
    ),
  );
  static const posCounter = ReceiptPrinterPreset(
    id: 'posCounter',
    name: 'POS Counter',
    personality: 'Retail / workhorse',
    paperWidthMm: 80,
    shell: ReceiptPrinterStyle(
      fontFamily: 'packages/receipt_printer/ReceiptSans',
      width: 392,
      shape: ReceiptPrinterShape.industrial,
      machineColor: Color(0xff45535f),
      surfaceColor: Color(0xff263540),
      brand: 'COUNTER / READY',
      radius: 4,
      depth: 28,
      padding: EdgeInsets.fromLTRB(32, 26, 32, 44),
      headerMinHeight: 42,
      screenMinHeight: 64,
      screenRadius: 4,
      overlap: 24,
      slotHeight: 12,
      slotInset: 42,
      outputWidthFactor: .79,
      outputInset: 0,
    ),
    receiptTheme: ReceiptThemeData(
      itemSpacing: 7,
      sectionSpacing: 10,
      titleStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
    ),
    paper: ReceiptPaperStyle(
      bottomEdge: ReceiptPaperEdge(
        shape: ReceiptPaperEdgeShape.zigzag,
        depth: 5,
        frequency: 32,
      ),
    ),
  );
  static const cinemaTicket = ReceiptPrinterPreset(
    id: 'cinemaTicket',
    name: 'Cinema Ticket',
    personality: 'After dark / admission',
    paperWidthMm: 58,
    shell: ReceiptPrinterStyle(
      fontFamily: 'packages/receipt_printer/ReceiptSans',
      width: 292,
      shape: ReceiptPrinterShape.retro,
      machineColor: Color(0xff713c3a),
      surfaceColor: Color(0xff442927),
      accentColor: Color(0xffefbd74),
      brand: 'BOX OFFICE',
      padding: EdgeInsets.fromLTRB(26, 18, 26, 36),
      headerMinHeight: 46,
      showScreen: false,
      depth: 20,
      overlap: 20,
      slotInset: 24,
      outputWidthFactor: .84,
      outputInset: 0,
    ),
    paperColor: Color(0xffffe7aa),
    paper: ReceiptPaperStyle(
      textureStrength: .13,
      topEdge: ReceiptPaperEdge(
        shape: ReceiptPaperEdgeShape.perforated,
        depth: 3,
      ),
      bottomEdge: ReceiptPaperEdge(
        shape: ReceiptPaperEdgeShape.ticket,
        depth: 10,
      ),
    ),
    receiptTheme: ReceiptThemeData(
      sectionTitleStyle: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      ),
      itemSpacing: 10,
      sectionSpacing: 20,
      bodyStyle: TextStyle(fontFamily: 'monospace', fontSize: 11, height: 1.6),
      titleStyle: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w900,
        height: 1.1,
      ),
      footerStyle: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        letterSpacing: 3,
      ),
    ),
    rip: ReceiptRipConfig(
      enabled: true,
      paperColor: Color(0xffffe7aa),
      physics: ReceiptRipPhysics(
        threshold: 72,
        maxPull: 100,
        spring: 420,
        damping: 34,
        duration: Duration(milliseconds: 260),
      ),
    ),
    confetti: ReceiptConfettiConfig(
      enabled: true,
      particleCount: 48,
      colors: [Color(0xffefbd74), Color(0xffa85452), Color(0xfffef8e8)],
    ),
  );
  static const discountToken = ReceiptPrinterPreset(
    id: 'discountToken',
    name: 'Discount Token',
    personality: 'Small / delightful',
    paperWidthMm: 58,
    shell: ReceiptPrinterStyle(
      fontFamily: 'packages/receipt_printer/ReceiptSans',
      width: 276,
      shape: ReceiptPrinterShape.compact,
      machineColor: Color(0xff627950),
      surfaceColor: Color(0xff405333),
      brand: 'GOOD THINGS',
      showScreen: false,
      texture: false,
      headerMinHeight: 20,
      depth: 12,
      overlap: 20,
      padding: EdgeInsets.fromLTRB(22, 16, 22, 30),
      slotInset: 24,
      outputWidthFactor: .82,
      outputInset: 0,
    ),
    paperColor: Color(0xffe7efcb),
    paper: ReceiptPaperStyle(
      bottomEdge: ReceiptPaperEdge(
        shape: ReceiptPaperEdgeShape.scalloped,
        depth: 7,
        frequency: 12,
      ),
    ),
    receiptTheme: ReceiptThemeData(
      sectionTitleStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
      itemSpacing: 8,
      sectionSpacing: 12,
      contentPadding: EdgeInsets.fromLTRB(18, 26, 18, 24),
      titleStyle: TextStyle(
        fontSize: 42,
        fontWeight: FontWeight.w900,
        height: 1.1,
      ),
      bodyStyle: TextStyle(fontFamily: 'sans-serif', fontSize: 11, height: 1.5),
      footerStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
    ),
    rip: ReceiptRipConfig(
      enabled: true,
      paperColor: Color(0xffe7efcb),
      physics: ReceiptRipPhysics(
        threshold: 48,
        maxPull: 64,
        spring: 500,
        damping: 40,
        detachDistance: 24,
        rotation: .02,
        duration: Duration(milliseconds: 200),
      ),
    ),
    confetti: ReceiptConfettiConfig(enabled: true, particleCount: 20),
  );

  static const kitchenOrder = ReceiptPrinterPreset(
    id: 'kitchenOrder',
    name: 'Kitchen Chef Ticket',
    personality: 'Commercial kitchen / expo line',
    paperWidthMm: 80,
    shell: ReceiptPrinterStyle(
      fontFamily: 'packages/receipt_printer/ReceiptSans',
      width: 380,
      shape: ReceiptPrinterShape.heavyDuty,
      machineColor: Color(0xff2a303c),
      surfaceColor: Color(0xff1e232d),
      accentColor: Color(0xffef4444),
      brand: 'EXPO / CHEF LINE',
      radius: 6,
      depth: 22,
      padding: EdgeInsets.fromLTRB(28, 22, 28, 38),
      headerMinHeight: 40,
      screenMinHeight: 44,
      screenRadius: 4,
      overlap: 22,
      slotHeight: 10,
      slotInset: 36,
      outputWidthFactor: .82,
      outputInset: 0,
    ),
    paperColor: Color(0xfffffef0),
    paper: ReceiptPaperStyle(
      textureStrength: .08,
      bottomEdge: ReceiptPaperEdge(
        shape: ReceiptPaperEdgeShape.zigzag,
        depth: 6,
        frequency: 28,
      ),
    ),
    receiptTheme: ReceiptThemeData(
      itemSpacing: 8,
      sectionSpacing: 14,
      titleStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
      sectionTitleStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.2,
      ),
      bodyStyle: TextStyle(fontFamily: 'monospace', fontSize: 11, height: 1.5),
    ),
    rip: ReceiptRipConfig(
      enabled: true,
      paperColor: Color(0xfffffef0),
      physics: ReceiptRipPhysics(resistance: .95, spring: 260, damping: 28),
    ),
  );
  static const mobileTerminal = ReceiptPrinterPreset(
    id: 'mobileTerminal',
    name: 'Mobile mPOS',
    personality: 'Handheld wireless payment',
    paperWidthMm: 58,
    shell: ReceiptPrinterStyle(
      fontFamily: 'packages/receipt_printer/ReceiptSans',
      width: 280,
      shape: ReceiptPrinterShape.handheld,
      machineColor: Color(0xff1e293b),
      surfaceColor: Color(0xff0f172a),
      accentColor: Color(0xff38bdf8),
      brand: 'TAP & PAY / 58',
      radius: 20,
      depth: 16,
      showScreen: false,
      padding: EdgeInsets.fromLTRB(20, 16, 20, 32),
      overlap: 18,
      slotInset: 22,
      outputWidthFactor: .86,
      outputInset: 0,
    ),
    paperColor: Color(0xfff8fafc),
    paper: ReceiptPaperStyle(
      bottomEdge: ReceiptPaperEdge(
        shape: ReceiptPaperEdgeShape.softTorn,
        depth: 4,
        frequency: 24,
      ),
    ),
    receiptTheme: ReceiptThemeData(
      itemSpacing: 6,
      sectionSpacing: 10,
      titleStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
      bodyStyle: TextStyle(fontFamily: 'sans-serif', fontSize: 11, height: 1.4),
      footerStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
    ),
    rip: ReceiptRipConfig(
      enabled: true,
      paperColor: Color(0xfff8fafc),
      physics: ReceiptRipPhysics(threshold: 54, spring: 380, damping: 30),
    ),
  );
  static const parkingPass = ReceiptPrinterPreset(
    id: 'parkingPass',
    name: 'Parking & Transit Kiosk',
    personality: 'Automated barrier gate entry',
    paperWidthMm: 58,
    shell: ReceiptPrinterStyle(
      fontFamily: 'packages/receipt_printer/ReceiptSans',
      width: 284,
      shape: ReceiptPrinterShape.kiosk,
      machineColor: Color(0xff334155),
      surfaceColor: Color(0xff1e293b),
      accentColor: Color(0xffeab308),
      brand: 'METRO PARK / GATE 04',
      radius: 8,
      depth: 20,
      padding: EdgeInsets.fromLTRB(22, 18, 22, 34),
      headerMinHeight: 36,
      overlap: 20,
      slotInset: 24,
      outputWidthFactor: .84,
      outputInset: 0,
    ),
    paperColor: Color(0xfffefce8),
    paper: ReceiptPaperStyle(
      topEdge: ReceiptPaperEdge(
        shape: ReceiptPaperEdgeShape.perforated,
        depth: 2,
      ),
      bottomEdge: ReceiptPaperEdge(
        shape: ReceiptPaperEdgeShape.fineSerrated,
        depth: 3,
        frequency: 26,
      ),
    ),
    receiptTheme: ReceiptThemeData(
      itemSpacing: 8,
      sectionSpacing: 12,
      titleStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
      bodyStyle: TextStyle(fontFamily: 'monospace', fontSize: 11, height: 1.5),
      footerStyle: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      ),
    ),
    rip: ReceiptRipConfig(
      enabled: true,
      paperColor: Color(0xfffefce8),
      physics: ReceiptRipPhysics(threshold: 60, spring: 340, damping: 26),
    ),
  );
  static const artisanBakery = ReceiptPrinterPreset(
    id: 'artisanBakery',
    name: 'Artisan Bakery Label',
    personality: 'Craft bakery & fresh deli',
    paperWidthMm: 58,
    shell: ReceiptPrinterStyle(
      fontFamily: 'packages/receipt_printer/ReceiptSans',
      width: 290,
      shape: ReceiptPrinterShape.rounded,
      machineColor: Color(0xffdfd7c6),
      surfaceColor: Color(0xffc5baa3),
      accentColor: Color(0xffb45309),
      statusTextColor: Color(0xff443a2c),
      brand: 'FLOUR & STONE',
      radius: 36,
      depth: 14,
      padding: EdgeInsets.fromLTRB(24, 18, 24, 32),
      overlap: 20,
      slotInset: 26,
      outputWidthFactor: .84,
      outputInset: 0,
    ),
    paperColor: Color(0xfffff8ec),
    paper: ReceiptPaperStyle(
      textureStrength: .14,
      bottomEdge: ReceiptPaperEdge(
        shape: ReceiptPaperEdgeShape.deckled,
        depth: 5,
        frequency: 18,
      ),
    ),
    receiptTheme: ReceiptThemeData(
      sectionTitleStyle: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
      itemSpacing: 8,
      sectionSpacing: 14,
      titleStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      bodyStyle: TextStyle(fontFamily: 'sans-serif', fontSize: 11, height: 1.5),
      footerStyle: TextStyle(fontSize: 10, fontStyle: FontStyle.italic),
    ),
    rip: ReceiptRipConfig(
      enabled: true,
      paperColor: Color(0xfffff8ec),
      physics: ReceiptRipPhysics(threshold: 50, spring: 300, damping: 24),
    ),
  );

  /// The complete curated collection, shared by the package and Gallery.
  static const all = [
    classicThermal,
    modern,
    posCounter,
    cinemaTicket,
    discountToken,
    kitchenOrder,
    mobileTerminal,
    parkingPass,
    artisanBakery,
  ];
}
