# Interactive paper and confetti

The interaction is opt-in and independent of receipt data, payment state and
printer transport. Existing callers are unchanged. English is the default;
physical pull direction and RTL text direction are separate settings.

```dart
final controller = ReceiptPrinterController();

ReceiptPrinter(
  controller: controller,
  interaction: ReceiptRipConfig.presets['natural']!,
  confetti: ReceiptConfettiConfig.presets['subtle']!,
  ripCallbacks: ReceiptRipCallbacks(
    onRipped: () => debugPrint('Receipt detached'),
  ),
  child: const ReceiptPaper(child: Text('Thank you')),
);

await controller.ripReceipt();
await controller.resetReceipt();
await controller.triggerConfetti();
// Dispose the controller in the owning State's dispose().
```

For a shell-free sheet, pass the same settings to `ReceiptCapture`. A controller
is optional if only gestures are needed. Use `ReceiptPaper` for the complementary
torn contour; arbitrary child widgets still move but do not acquire that contour.
Runnable controller example: [capture_example.dart](../example/lib/capture_example.dart).

## Interaction contract

- The ready/complete stage enables pulling. Processing/printing blocks it.
- `idle → pulling → armed → ripping → detached`; cancellation/reset passes
  through `resetting` and returns to `idle`. Armed is a synchronous notification.
- Threshold measures pointer travel, while nonlinear resistance limits visible
  displacement. A forward fling can tear after at least 15% of threshold travel.
- Four physical directions and an omnidirectional mode work with touch and mouse.
  A drag against the configured direction springs back without tearing.
- Detached paper remains mounted and readable. Reset returns the same content;
  it does not mutate items or re-run a payment. Optional auto-reset uses one timer.
- Repeated tear requests during a flight do not start duplicate flights.
  Reset/unmount cancels a flight and resolves its Future without `onRipped`.
  Commands against an unmounted/disposed controller fail with `StateError`.
- Controller listeners expose `ripState`, `ripProgress`, and `isCelebrating`.
  `onStart`, `onThresholdReached`, `onRipped`, `onCancelled`, `onStateChanged`
  and coalesced normalized `onProgress` are available as host hooks.
- Events caused by configuration/system-preference changes are delivered after
  the current frame, so host callbacks can safely update an ancestor widget.
- Replacing the interaction configuration or print stage resets the pose.
  Keep immutable configuration instances stable across unrelated builds.

`ReceiptRipPhysics` exposes threshold, resistance, maximum pull, spring stiffness,
damping, fling velocity, released momentum, gravity, rotation, travel and duration.
Presets include `natural`, `soft`, `snappy`, `playful` and `minimal`.

The tear guide (hidden, perforated, dashed, serrated, straight guide or torn) is
separate from the final top contour. The remnant and detached edge use the same
deterministic contour, also used for paper clipping, fill, border and shadow.
Set `paperColor` to the sheet tint and reserve top padding for `tearOffset` plus
edge depth. Custom sample patterns use the existing bounded paper-edge API.
The shell paints in front during feeding and behind detached paper.

## Accessibility and long receipts

Use `ReceiptGrabArea.bottom()` or `.handle()` to leave most of a long sheet
available for scrolling. `.entire()` intentionally owns drags over the whole
sheet; `.custom()` offers bounded dimensions/alignment. Grab targets are at least
48 logical pixels unless the actual sheet is smaller. Hint and semantic labels
are host-localizable; Enter/Space tears or resets, Escape cancels, and a screen
reader can invoke the same action. Gallery also provides explicit buttons.

System reduced motion cannot be overridden off: it removes spring/flight motion
and particles, while retaining direct manipulation and immediate tear/reset.
Haptics are optional and ignored on unsupported platforms. Sound is silent by default. `ReceiptAudioConfig` enables the bundled web effect;
native apps provide `onPlay`. Browser activation and permissions still apply.

Motion retains the receipt subtree. Torn-state changes repaint the paper contour,
not receipt data on every frame. Confetti uses one bounded vector painter, up to
160 particles; it creates no particle widgets/images or persistent timer.
Rotation is capped to a 48-pixel lateral sweep for very tall sheets. The Gallery
still eagerly lays out at most 200 items for full-document capture; it does not
claim constant memory or virtualized full-sheet export. Leave external space for
the chosen motion envelope, especially for extreme custom velocity/gravity.

## Captures

| Target | Attached / pulling | Detached |
| --- | --- | --- |
| `captureReceipt` | Full, untransformed sheet | Full untransformed sheet with its torn top |
| `capturePrinterPreview` | Settled printer + sheet; rejects active pull/flight/reset | Printer + transformed detached sheet, bounds expanded to include both |

Confetti, hints and keyboard focus decoration are excluded. Printer capture
temporarily suppresses affordances and waits for a painted frame; leave the host
mounted until the Future completes. Normal capture pixel/dimension limits remain.
Very tall documents need lower `pixelRatio` or application-owned pagination.

## Celebrations

Confetti is independently opt-in. Presets: `off`, `tiny`, `subtle`, `celebration`,
`colorBurst`, `monochrome`, `brand`. Configure a single automatic trigger:
`onRip`, `onPrinted`, `onCapture`, `onCodeCopied`, or `manual`. A manual command
always works when enabled. `onPrinted` means a transition from an incomplete
stage, not the first mount of an already complete receipt. Hosts emit code-copy
events only after clipboard success; the Gallery copy action does not trigger a burst.

Colors, count, duration, gravity, launch velocity, spread, size, opacity, spin,
fade, seed, angle and slot/tear/center/custom origin are configurable. Repeated
bursts replace the active burst rather than accumulating particle systems.
Effects are decorative, ignore hit testing and are excluded from semantics.
