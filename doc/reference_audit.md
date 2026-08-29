# Reference audit

Audited against PersianLabs/ui commit
`bbcbf235059feabfb91b377773d09030f5581a3f` (2026-08-26), including the
component, registry copy, registry metadata, API table, documentation, and all
three examples.

## License finding

The reference repository has no license file, no package-level license field,
and GitHub reports no detected license. Its documentation credits the earlier
Dqnamo experiment and says the PersianLabs component was rebuilt. Therefore
this package does not copy source code. It independently implements the
observable interaction and visual ideas using Flutter primitives. PersianLabs
and Dqnamo are credited for inspiration only; neither endorses this package.

## Behavioral specification

| Area | Findings |
| --- | --- |
| Component purpose | A tactile checkout visualization: a dark printer machine feeds a receipt as payment progresses. It is not a receipt data model, formatter, exporter, or hardware driver. |
| Inputs | The only custom root prop is `stage`; all compound parts otherwise accept native element props, children, and classes. |
| Receipt structure | Arbitrary caller-owned content inside `Paper`. The examples conventionally use merchant header, item, summary rows, emphasized total, payment metadata, and an optional barcode-like decoration. |
| Row model | No built-in row or item model. Flex layouts in examples place labels/details at the logical start and amounts at the logical end. |
| Formatting | No built-in currency, number, quantity, discount, tax, or total calculations. Example strings are preformatted by callers. |
| Variants | Stages are `processing`, `printing`, and `complete`. Examples cover retail, subscription, and Persian RTL content. |
| Styling | Dark rounded machine, subtle texture, recessed near-black screen, status light, narrow slot, warm off-white monospaced paper, top shadow, and a serrated bottom edge. |
| Dimensions | Root is full width with a `max-w-sm` ceiling. Machine is full width. Output is about 84% of the machine width in the PersianLabs version. |
| Alignment | Root is centered. Header uses space-between. Receipt content controls its own alignment with logical flex behavior. |
| Directionality | Direction is inherited. The RTL example places Persian content naturally while preformatted amount strings remain easy to scan. |
| Motion | Processing keeps paper hidden. Printing feeds it from about -96% to 0% over 2.4 seconds with short pauses. Complete shows it fully. Reduced-motion disables the feed animation. |
| Accessibility | The PersianLabs component disables the spinner for reduced motion but has little explicit semantics. The credited Dqnamo version adds a labelled section, polite status updates, and hides incomplete paper from assistive technology. |
| Edge cases | The component delegates wrapping, missing values, and row count to caller content. Its clipped output viewport is not virtualized. |
| Dependencies | React, a class-name merger, Lucide icons, Motion, and Tailwind CSS. None are needed in Flutter. |
| Flutter mapping | A stateful animation shell using `AnimationController`, `MediaQuery.disableAnimations`, semantic status announcements, directional spacing/alignment, a custom paper-edge clipper, and a separate typed `ReceiptView`. |

## Public API decision

`ReceiptPrinter` owns the machine and stage animation. `ReceiptView` owns typed
receipt layout and can also be used alone for export or embedding. `Receipt`,
`ReceiptItem`, `ReceiptTotal`, and `ReceiptMetadata` are immutable. Formatting
is injected through `ReceiptFormatter`; the bundled formatter uses integer
minor units and fixed-point quantities. `ReceiptThemeData` is a Flutter
`ThemeExtension` and may be installed globally or passed locally.

Physical Bluetooth, USB, network, ESC/POS, and PDF output are deliberately
outside the initial package. Flutter apps can capture or print `ReceiptView`
using their chosen platform/export package without coupling transport to the
receipt UI.

## Current verification — 2026-08-27

Rechecked against `3a02c752b75fc96598e335f89d015a726dbcfd4a` using
the GitHub recursive tree, component source, all three examples, documentation,
API table, UI manifest, root README, shared styles, `cn`, and `joinWithNbsp`.
No receipt-specific tests or license file appeared in the tree; GitHub's
repository API returned `license: null`. The README invites copying but does
not supply formal license terms. No upstream code, images, or fonts will be
redistributed. This is not a legal opinion or a claim of upstream licensing.

Source: https://github.com/persianlabs/ui/tree/3a02c752b75fc96598e335f89d015a726dbcfd4a

### Complete input and behavior contract

- `Root`: native section attributes, children, class overrides; optional stage
  defaults to complete. No receipt/item/payment props are required.
- `Machine`, `Header`, `Screen`, `Status`, `Output`: native div attributes and
  children. `Paper`: article attributes plus inline style override.
- Status has a default approval label, not automatic localized stage labels.
  Its green check becomes a blue/amber spinner when printing/processing.
- There is no internal payment operation, stage timer, completion event,
  currency formatter, quantity calculation, discount validation, tax engine,
  subtotal, grand-total computation, header/footer schema or metadata model.
  Examples supply these as ordinary child markup and preformatted strings.
- Examples replay with a 700 ms processing delay and 2500 ms printing delay;
  those timers belong to examples, not the component. The output feed lasts
  2400 ms with pauses. Parent stage updates remain authoritative.
- The core processing transform is -96%, leaving a small sliver and retaining
  layout height. Examples instead unmount output during processing. Flutter
  retains layout like the core; unfinished paper is excluded from semantics.
- Root max width is Tailwind `sm` (normally 384 CSS px). Output width is 84%,
  with 8 px horizontal inset, overlapping the machine by 16 px. Paper inset
  is 20/24/40 px (horizontal/top/bottom). Serration depth is 5 px with 40 teeth.
- Machine padding is 12 px, bottom 32 px, radius 25.6 px. Header minimum
  nominal height is 40 px; screen inset is 16/12 px, radius 12 px.
- Light paper is warm white; dark mode still uses light cream paper. Body
  defaults to Geist Mono with Vazirmatn fallback in shared CSS. Flutter lets
  applications supply their own font family and fallback list.
- Long example product names truncate; generic child content can wrap. Flutter
  defaults to wrapping (an intentional accessibility improvement). Amounts
  use a bounded trailing column and logical end alignment. At narrow widths
  or large text scales rows stack without shrinking accessibility text.
- Persian example inherits RTL, uses preformatted Persian digits, and joins
  currency with a nonbreaking space. It does not convert digits itself.
- There is no print stylesheet, paper-size/DPI contract, browser print call,
  export implementation, hardware integration, virtualization, or pagination.
- React context, DOM data selectors, Tailwind merging, Motion and Lucide are
  implementation choices, not Flutter dependencies. CSS texture and inset
  lighting are approximated with canvas decoration, not copied source.

### Package decisions and acceptance boundaries

The public pub.dev API returned HTTP 404 for `receipt_printer` on 2026-08-27.
Retain the existing idiomatic name, but availability is not a reservation.
The package is a UI library, not a printer transport.

`ReceiptPrinter(child: ReceiptView(receipt: ...), stage: ...)` keeps arbitrary
composition. `ReceiptView.scrollable` uses indexed lazy sections/items.
`ReceiptThemeData` centralizes paper appearance and typography;
`ReceiptPrinterStyle` centralizes machine appearance. `ReceiptBuilders` owns
optional header/item/total/footer/separator overrides and content slots.

Money is integer minor units, bounded to JavaScript-safe integers for web
parity. Quantities are exact thousandths. Multiplication uses BigInt and rounds
half up once per line. Negative adjustments are explicit `ReceiptTotal` rows;
taxes and reconciliation remain caller-owned. Labels are never inferred.

PNG capture is included as a separate, explicitly bounded on-screen renderer.
It captures a painted `RepaintBoundary` supplied by the application, never an
unbuilt lazy list, and imposes a pixel ceiling. PDF/transport dependencies and
dummy hardware adapters are not included.

Golden images are reviewed Flutter baselines, not proof of browser pixel
equivalence. Profile timings describe this machine only; mobile device and
assistive-technology validation remain separate release checks.

## Architecture

```text
Receipt models -> ReceiptFormatter -> ReceiptView
                                      |
ReceiptPrinterStage -> ReceiptPrinter +-- custom builders/widgets
                                      |
ReceiptThemeData ---------------------+
```

Static mode builds a complete, naturally sized receipt for screenshots and
printing. Scrollable mode uses `ListView.builder` for large interactive
receipts. The default animated machine feeds a measurable static document.
The subsequent customization extension adds `outputHeight`: this feeds a
bounded lazy viewport while keeping the shell stationary. It is a visual
viewport animation, not a simulation of feeding the entire long document.
Five paper cuts and four configurable shell presets are independent additions,
not claims of variants supplied by the reference.

## Implementation roadmap

1. Build immutable models and exact fixed-point formatting.
2. Define theme tokens and receipt primitives.
3. Implement typed static and lazy receipt layouts.
4. Implement stage semantics, status, machine, paper edge, and reduced motion.
5. Add formatter, model, widget, RTL, customization, and stress checks.
6. Add a runnable example, package documentation, CI, and publication checks.
