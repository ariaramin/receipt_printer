import 'package:flutter/material.dart';
import 'package:receipt_printer/receipt_printer.dart';

import '../gallery_controller.dart';

class GalleryPrinter extends StatelessWidget {
  const GalleryPrinter({required this.controller, super.key});
  final GalleryController controller;

  Widget? _buildCustomPanel(String panelMode, ReceiptPrinterStyle style) {
    return switch (panelMode) {
      'batteryWifi' => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: style.screenColor,
          borderRadius: BorderRadius.circular(style.screenRadius),
          border: Border.all(color: const Color(0x66000000)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.wifi_rounded,
                  size: 14,
                  color: style.screenTextColor,
                ),
                const SizedBox(width: 4),
                Text(
                  'POS-ONLINE',
                  style: TextStyle(
                    fontFamily: style.fontFamily ?? 'monospace',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: style.screenTextColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '98%',
                  style: TextStyle(
                    fontFamily: style.fontFamily ?? 'monospace',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: style.screenTextColor,
                  ),
                ),
                const SizedBox(width: 3),
                Icon(
                  Icons.battery_5_bar_rounded,
                  size: 14,
                  color: style.screenTextColor,
                ),
              ],
            ),
          ],
        ),
      ),
      'orderCounter' => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: style.screenColor,
          borderRadius: BorderRadius.circular(style.screenRadius),
          border: Border.all(color: const Color(0x66000000)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xff22c55e),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'ORDER #402',
                  style: TextStyle(
                    fontFamily: style.fontFamily ?? 'monospace',
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: style.screenTextColor,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
            Text(
              'LIVE QUEUE',
              style: TextStyle(
                fontFamily: style.fontFamily ?? 'monospace',
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: style.screenTextColor.withValues(alpha: 0.7),
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
      'minimalChip' => Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: style.screenColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x44000000)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xff0284c7),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                'READY',
                style: TextStyle(
                  fontFamily: style.fontFamily ?? 'monospace',
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: style.screenTextColor,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
      'none' => const SizedBox.shrink(),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = controller.config;
    final panelMode = c.s('panelWidget');
    final customPanel = _buildCustomPanel(panelMode, c.shell);

    return RepaintBoundary(
      child: ReceiptPrinter(
        key: ValueKey(controller.generation),
        preset: c.preset,
        style: c.shell,
        paper: c.paper,
        receiptTheme: c.theme,
        panel: customPanel,
        controller: controller.capture,
        interaction: c.rip,
        confetti: c.confetti,
        audio: ReceiptAudioConfig(
          enabled: c.audio.enabled,
          volume: c.audio.volume,
          sound: c.soundAsset.isEmpty ? null : ReceiptSound.asset(c.soundAsset),
          onError: (_) => controller.message(
            'Sound unavailable. Check your asset or browser audio settings.',
          ),
        ),
        textDirection: c.b('rtl') ? TextDirection.rtl : TextDirection.ltr,
        child: ReceiptView(
          receipt: c.receipt,
          formatter: ReceiptFormatter(currency: 'USD'),
        ),
      ),
    );
  }
}
