# Using receipt_printer

Start with the [README quick start](../README.md#install). All examples use the
single public import `package:receipt_printer/receipt_printer.dart` alongside
Flutter Material. The package is UI only; your app owns data, payments, transport
and file storage. CI and Gallery development use Flutter 3.47.0 / Dart 3.13.0.

## Document data and totals

Use integers in your currency's smallest unit. A price of `450` with the default
two-decimal formatter displays `4.50`. Quantities use thousandths; `1500` is 1.5.
Each line rounds half-up once. Inputs and calculated amounts must remain within
JavaScript's portable integer range (absolute value at most 9007199254740991).
Blank item/total labels, negative unit prices and nonpositive quantities throw
`ArgumentError`. Validate external data before constructing models.

```dart
final receipt = Receipt(
  title: 'Corner café',
  items: [
    ReceiptItem(title: 'Coffee', unitPrice: 450, quantityMillis: 2000),
  ],
  totals: [
    ReceiptTotal(label: 'Subtotal', amount: 900),
    ReceiptTotal(label: 'Discount', amount: -100),
    ReceiptTotal(label: 'Total', amount: 800, emphasized: true),
  ],
  footer: 'Thank you',
);
```

`receipt.subtotal` sums line amounts; it does not add taxes, deduct discounts or
create a total row. `ReceiptTotal` is display data. The Gallery preserves these
rows when items change: update totals explicitly in the Receipt controls. Never
use demo totals as transaction calculations.

`copyWith` retains fields when passed null; replace optional text with an empty
string to hide it. Use `clearCode: true` to remove a code. Lists are snapshotted
and immutable. Optional metadata and named sections support tickets without items.

## Printer stages and lifecycle

`ReceiptPrinterStage.processing`, `.printing` and `.complete` are parent-owned
visual states. Printing does not automatically complete or execute a payment.
Change away from printing and back to replay the feed. The default is complete.

```dart
ReceiptPrinter(
  stage: ReceiptPrinterStage.printing,
  preset: ReceiptPrinterPreset.modern,
  labels: const ReceiptPrinterLabels(
    processing: 'Preparing',
    printing: 'Printing',
    complete: 'Ready',
  ),
  child: ReceiptView(receipt: receipt),
)
```

Keep a controller in the owning State, never create one during `build`.
Dispose it in `dispose`. Tear/reset commands require a mounted host; capture also
requires a painted frame. See the runnable [capture example](../example/lib/capture_example.dart)
and [interaction contract](interaction.md).

## Customization and precedence

| Concern | Preset default | Override |
| --- | --- | --- |
| Housing, width, slot, feed duration | `preset.shell` | `ReceiptPrinter.style` |
| Edges, height, grain, contour shadow | `preset.paper` | `ReceiptPrinter.paper` |
| Ink, paper tint, type and spacing | `preset.theme` | `ReceiptPrinter.receiptTheme` |
| Tear physics and affordance | `preset.rip` | `ReceiptPrinter.interaction` |
| Particle effects | `preset.confetti` | `ReceiptPrinter.confetti` |
| Audio | Silent | `ReceiptPrinter.audio` |

Overrides replace their configuration group. Use the group's `copyWith` to keep
other preset defaults. Explicit `ReceiptView.theme` and `.paperStyle` win locally.
Without a preset the legacy defaults remain. Applications can install a
`ReceiptThemeData` theme extension; per-widget settings take precedence.

`ReceiptBuilders` replaces headers, item/total rows, footers and separators, and
accepts logo/code widgets. Your app owns accessibility labels for custom widgets.
Use `ReceiptCode` for built-in QR and Code 128; encoding validates payloads but
does not verify a destination or guarantee scanning at arbitrary sizes.

## Long documents and capture

Prefer a natural `ReceiptView` inside an outer `SingleChildScrollView`. Fixed
paper height is a minimum, not a crop. Full documents are eager and grow in
memory with content. The Gallery limits adding items to 200.

For large datasets, `ReceiptView.scrollable` requires a bounded parent; combine
it with `ReceiptPrinter.outputHeight` when using a shell. That constructor is
lazy and its capture contains the visible viewport only. Full-sheet PNG capture
requires the natural constructor; reduce `pixelRatio` or paginate in your app if
capture exceeds dimension/pixel limits. Leave room for motion and shadows.

## RTL, localization and accessibility

Provide localized receipt text, machine labels and interaction hint/semantic
labels. The Gallery itself uses English controls. For Persian content:

```dart
ReceiptView(
  receipt: Receipt(title: 'کافه', items: [
    ReceiptItem(title: 'قهوه', unitPrice: 85000),
  ]),
  textDirection: TextDirection.rtl,
  formatter: ReceiptFormatter.persian(),
)
```

The Persian formatter defaults to zero decimal places and a Toman label; it does
not convert currency. The bundled Vazirmatn font supports Persian glyphs.
Use `ReceiptPrinter.textDirection` for a whole printer. Keep keyboard and
screen-reader actions available, and respect system reduced motion.

## Gallery workflow

Select one of the nine presets, change settings, then use **Copy API**. Paste
inside a widget tree with the public imports from the README. No private Gallery
classes are needed. The generator escapes strings and emits only changed groups.
The generated API fixtures are compiled and compared with preview pixels in CI.

Reset preset, switching presets and refreshing discard session edits. There is
no draft persistence, JSON import/export, account or backend. Copy first.
Custom audio asset keys apply to your consuming app; they cannot load arbitrary
local files into the hosted Gallery. Leave the key empty to preview bundled audio.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Receipt total looks wrong | Totals are caller-owned; recompute them in your app. |
| Printing never completes | Update the parent-owned stage explicitly. |
| Long receipt overflows | Use an outer scroll view or a bounded lazy viewport. |
| Capture fails or crops | Wait for paint; check pixel budgets and viewport mode. |
| Tear does nothing | Enable interaction and use the complete stage. |
| Sound is silent | Enable audio, interact first and check browser permissions; native apps need `onPlay`. |
| Font differs in custom content | Register app-owned fonts; preset fonts are bundled. |
| Copy fails | Use HTTPS or localhost and allow clipboard access. |
| Hosted Gallery is blank | Follow the [Pages checks](github_pages_deployment.md#troubleshooting). |

Native audio playback, physical-device performance, printer hardware and payment
integration require separate application testing. Widget tests do not establish
those capabilities.
