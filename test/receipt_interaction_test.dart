import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_printer/receipt_printer.dart';

Widget host(
  ReceiptPrinterController controller, {
  ReceiptRipConfig interaction = const ReceiptRipConfig(enabled: true),
  ReceiptRipCallbacks callbacks = const ReceiptRipCallbacks(),
  bool reduced = false,
  bool rtl = false,
  ReceiptConfettiConfig confetti = const ReceiptConfettiConfig(),
  ReceiptPrinterStage stage = ReceiptPrinterStage.complete,
}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: SingleChildScrollView(
      child: Center(
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: ReceiptPrinter(
            controller: controller,
            stage: stage,
            confetti: confetti,
            interaction: interaction,
            ripCallbacks: callbacks,
            child: const ReceiptPaper(
              child: SizedBox(height: 220, child: Text('Retained receipt')),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'changing system motion preference mid-flight safely notifies the host',
    (tester) async {
      final controller = ReceiptPrinterController();
      final reduced = ValueNotifier(false), finished = ValueNotifier(0);
      await tester.pumpWidget(
        ListenableBuilder(
          listenable: Listenable.merge([reduced, finished]),
          builder: (_, _) => host(
            controller,
            reduced: reduced.value,
            callbacks: ReceiptRipCallbacks(onRipped: () => finished.value++),
          ),
        ),
      );
      final flight = controller.ripReceipt();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      reduced.value = true;
      await tester.pumpAndSettle();
      await flight;
      expect(controller.ripState, ReceiptRipState.detached);
      expect(finished.value, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      reduced.dispose();
      finished.dispose();
    },
  );
  testWidgets(
    '1000 retained content rows do not rebuild during motion or bursts',
    (tester) async {
      final controller = ReceiptPrinterController();
      var builds = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: SingleChildScrollView(
            child: ReceiptPrinter(
              controller: controller,
              interaction: const ReceiptRipConfig(enabled: true),
              confetti: const ReceiptConfettiConfig(enabled: true),
              child: ReceiptPaper(
                child: Column(
                  children: List.generate(
                    1000,
                    (_) => _TrackedReceiptRow(() => builds++),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(builds, 1000);
      final tear = controller.ripReceipt();
      await tester.pumpAndSettle();
      await tear;
      final reset = controller.resetReceipt();
      await tester.pumpAndSettle();
      await reset;
      expect(builds, 1000);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );
  testWidgets(
    'callbacks can cancel a threshold without starting a stale flight',
    (tester) async {
      final controller = ReceiptPrinterController();
      var ripped = 0;
      await tester.pumpWidget(
        host(
          controller,
          callbacks: ReceiptRipCallbacks(
            onThresholdReached: () {
              controller.cancelRip();
            },
            onRipped: () => ripped++,
          ),
        ),
      );
      final request = controller.ripReceipt();
      await tester.pumpAndSettle();
      await request;
      expect(controller.ripState, ReceiptRipState.idle);
      expect(ripped, 0);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );
  testWidgets(
    'mouse pulls support every physical direction, independent of RTL',
    (tester) async {
      for (final direction in ReceiptRipDirection.values) {
        final controller = ReceiptPrinterController();
        await tester.pumpWidget(
          host(
            controller,
            interaction: ReceiptRipConfig(
              enabled: true,
              direction: direction,
              grabArea: const ReceiptGrabArea.entire(),
            ),
            rtl: true,
          ),
        );
        await tester.pumpAndSettle();
        final delta = switch (direction) {
          ReceiptRipDirection.down => const Offset(10, 130),
          ReceiptRipDirection.up => const Offset(10, -130),
          ReceiptRipDirection.left => const Offset(-130, 10),
          ReceiptRipDirection.right => const Offset(130, 10),
          ReceiptRipDirection.all ||
          ReceiptRipDirection.any => const Offset(90, 90),
        };
        final gesture = await tester.startGesture(
          tester.getCenter(find.bySemanticsLabel('Tear receipt')),
          kind: PointerDeviceKind.mouse,
        );
        await gesture.moveBy(delta);
        await gesture.up();
        await tester.pumpAndSettle();
        expect(
          controller.ripState,
          ReceiptRipState.detached,
          reason: direction.name,
        );
        await tester.pumpWidget(const SizedBox());
        controller.dispose();
      }
    },
  );

  testWidgets(
    'fling threshold, disabled interaction and incomplete printing are guarded',
    (tester) async {
      final controller = ReceiptPrinterController();
      await tester.pumpWidget(
        host(
          controller,
          interaction: const ReceiptRipConfig(
            enabled: true,
            physics: ReceiptRipPhysics(threshold: 400, flingVelocity: 200),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.fling(
        find.bySemanticsLabel('Tear receipt'),
        const Offset(0, 85),
        1200,
      );
      await tester.pumpAndSettle();
      expect(controller.ripState, ReceiptRipState.detached);
      await tester.pumpWidget(
        host(controller, interaction: const ReceiptRipConfig()),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Tear receipt'), findsNothing);
      await expectLater(controller.ripReceipt(), throwsStateError);
      await tester.pumpWidget(
        host(controller, stage: ReceiptPrinterStage.processing),
      );
      await tester.pump();
      await expectLater(controller.ripReceipt(), throwsStateError);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );

  testWidgets(
    'reset interrupts flight, duplicate commands do not duplicate callbacks',
    (tester) async {
      final controller = ReceiptPrinterController();
      var ripped = 0, cancelled = 0;
      await tester.pumpWidget(
        host(
          controller,
          callbacks: ReceiptRipCallbacks(
            onRipped: () => ripped++,
            onCancelled: () => cancelled++,
          ),
        ),
      );
      final first = controller.ripReceipt(), repeated = controller.ripReceipt();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final reset = controller.resetReceipt();
      await tester.pumpAndSettle();
      await Future.wait([first, repeated, reset]);
      expect([ripped, cancelled], [0, 1]);
      final finalTear = controller.ripReceipt();
      await tester.pumpAndSettle();
      await finalTear;
      await controller.ripReceipt();
      expect(ripped, 1);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      await expectLater(controller.resetReceipt(), throwsStateError);
    },
  );

  testWidgets(
    'keyboard alternative and automatic reset retain receipt content',
    (tester) async {
      final controller = ReceiptPrinterController();
      await tester.pumpWidget(
        host(
          controller,
          interaction: const ReceiptRipConfig(
            enabled: true,
            autoReset: true,
            resetDelay: Duration(milliseconds: 300),
          ),
          reduced: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(controller.ripState, ReceiptRipState.detached);
      await tester.pump(const Duration(milliseconds: 350));
      expect(controller.ripState, ReceiptRipState.idle);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(controller.ripState, ReceiptRipState.detached);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(controller.ripState, ReceiptRipState.idle);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );

  testWidgets(
    'confetti triggers are finite, replaceable and reduced-motion aware',
    (tester) async {
      final controller = ReceiptPrinterController();
      const confetti = ReceiptConfettiConfig(
        enabled: true,
        trigger: ReceiptConfettiTrigger.onPrinted,
      );
      await tester.pumpWidget(
        host(
          controller,
          confetti: confetti,
          stage: ReceiptPrinterStage.processing,
        ),
      );
      await tester.pump();
      await tester.pumpWidget(host(controller, confetti: confetti));
      expect(controller.isCelebrating, isTrue);
      await tester.pumpAndSettle();
      expect(controller.isCelebrating, isFalse);
      await controller.triggerConfetti(ReceiptConfettiTrigger.onCodeCopied);
      expect(controller.isCelebrating, isFalse);
      final first = controller.triggerConfetti();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      final second = controller.triggerConfetti();
      await tester.pumpAndSettle();
      await Future.wait([first, second]);
      expect(controller.isCelebrating, isFalse);
      await tester.pumpWidget(
        host(controller, confetti: confetti, reduced: true),
      );
      await controller.triggerConfetti();
      expect(controller.isCelebrating, isFalse);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );
  testWidgets(
    'slow pull cancels; threshold tears once; reset permits another tear',
    (tester) async {
      final controller = ReceiptPrinterController();
      final states = <ReceiptRipState>[];
      var started = 0, cancelled = 0, ripped = 0, armed = 0;
      await tester.pumpWidget(
        host(
          controller,
          callbacks: ReceiptRipCallbacks(
            onStart: () => started++,
            onCancelled: () => cancelled++,
            onThresholdReached: () => armed++,
            onRipped: () => ripped++,
            onStateChanged: states.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final grab = find.bySemanticsLabel('Tear receipt');
      final gesture = await tester.startGesture(tester.getCenter(grab));
      await gesture.moveBy(const Offset(0, 38));
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.ripState, ReceiptRipState.pulling);
      expect(controller.ripProgress, inExclusiveRange(0, 1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(controller.ripState, ReceiptRipState.idle);
      expect(cancelled, 1);
      final tear = await tester.startGesture(tester.getCenter(grab));
      await tear.moveBy(const Offset(20, 130));
      await tester.pump();
      await tear.up();
      await tester.pumpAndSettle();
      expect(controller.ripState, ReceiptRipState.detached);
      expect(
        states,
        containsAllInOrder([
          ReceiptRipState.pulling,
          ReceiptRipState.armed,
          ReceiptRipState.ripping,
          ReceiptRipState.detached,
        ]),
      );
      expect([started, armed, ripped], [2, 1, 1]);
      expect(find.text('Retained receipt'), findsOneWidget);
      final reset = controller.resetReceipt();
      await tester.pumpAndSettle();
      await reset;
      expect(controller.ripState, ReceiptRipState.idle);
      final again = controller.ripReceipt();
      await tester.pumpAndSettle();
      await again;
      expect(ripped, 2);
      await tester.pumpWidget(const SizedBox());
      await expectLater(controller.ripReceipt(), throwsStateError);
      controller.dispose();
    },
  );

  testWidgets(
    'reduced motion keeps programmatic and semantic actions available',
    (tester) async {
      final controller = ReceiptPrinterController();
      await tester.pumpWidget(host(controller, reduced: true));
      await tester.pumpAndSettle();
      await controller.ripReceipt();
      await tester.pump();
      expect(controller.ripState, ReceiptRipState.detached);
      await controller.resetReceipt();
      await tester.pump();
      expect(controller.ripState, ReceiptRipState.idle);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );
}

class _TrackedReceiptRow extends StatelessWidget {
  const _TrackedReceiptRow(this.onBuild);
  final VoidCallback onBuild;
  @override
  Widget build(BuildContext context) {
    onBuild();
    return const SizedBox(height: 20, child: Text('Retained line'));
  }
}
