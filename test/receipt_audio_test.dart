import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';

void main() {
  testWidgets('separation hook and confetti synchronize, once per tear', (
    tester,
  ) async {
    final c = ReceiptPrinterController();
    var tears = 0, flights = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          child: ReceiptPrinter(
            controller: c,
            interaction: const ReceiptRipConfig(enabled: true),
            confetti: const ReceiptConfettiConfig(enabled: true),
            ripCallbacks: ReceiptRipCallbacks(
              onTear: () => tears++,
              onRipped: () => flights++,
            ),
            child: const ReceiptPaper(child: SizedBox(height: 180)),
          ),
        ),
      ),
    );
    final flight = c.ripReceipt();
    expect(tears, 1);
    expect(flights, 0);
    expect(c.isCelebrating, isTrue);
    unawaited(c.ripReceipt());
    expect(tears, 1);
    await tester.pumpAndSettle();
    await flight;
    expect(flights, 1);
    final reset = c.resetReceipt();
    await tester.pumpAndSettle();
    await reset;
    final next = c.ripReceipt();
    expect(tears, 2);
    await tester.pumpAndSettle();
    await next;
    await tester.pumpWidget(const SizedBox());
    c.dispose();
    expect(tears, 2);
  });
  test('audio defaults are silent and volume is bounded', () {
    expect(const ReceiptAudioConfig().audible, isFalse);
    expect(
      const ReceiptAudioConfig(enabled: true, ripSound: false).audible,
      isFalse,
    );
    expect(const ReceiptAudioConfig(enabled: true, volume: 0).audible, isFalse);
    expect(const ReceiptAudioConfig(enabled: true).audible, isTrue);
    expect(() => ReceiptAudioConfig(volume: double.nan), throwsAssertionError);
  });
  testWidgets(
    'public audio adapter receives volume and custom asset at separation',
    (tester) async {
      final controller = ReceiptPrinterController();
      ReceiptAudioConfig? played;
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: SingleChildScrollView(
            child: ReceiptPrinter(
              preset: ReceiptPrinterPreset.cinemaTicket,
              controller: controller,
              audio: ReceiptAudioConfig(
                enabled: true,
                volume: .25,
                sound: const ReceiptSound.asset('assets/custom.wav'),
                onPlay: (config) {
                  played = config;
                  calls++;
                },
              ),
              child: ReceiptView(
                receipt: ReceiptPrinterPreset.cinemaTicket.receipt,
              ),
            ),
          ),
        ),
      );
      final flight = controller.ripReceipt();
      expect(calls, 1);
      expect(played!.volume, .25);
      expect(played!.sound!.asset, 'assets/custom.wav');
      expect(controller.isCelebrating, isTrue);
      await tester.pumpAndSettle();
      await flight;
      final reset = controller.resetReceipt();
      await tester.pumpAndSettle();
      await reset;
      expect(controller.ripState, ReceiptRipState.idle);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );
  testWidgets('audio failure does not prevent the tear', (tester) async {
    final controller = ReceiptPrinterController();
    Object? failure;
    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          child: ReceiptPrinter(
            preset: ReceiptPrinterPreset.modern,
            controller: controller,
            audio: ReceiptAudioConfig(
              enabled: true,
              onPlay: (_) => throw StateError('Unavailable player'),
              onError: (e) => failure = e,
            ),
            child: ReceiptView(receipt: ReceiptPrinterPreset.modern.receipt),
          ),
        ),
      ),
    );
    final flight = controller.ripReceipt();
    await tester.pumpAndSettle();
    await flight;
    expect(failure, isStateError);
    expect(controller.ripState, ReceiptRipState.detached);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });
}
