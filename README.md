# receipt_printer

![receipt_printer for Flutter](assets/banner.png)

Build polished receipts, tickets, coupons, and printer previews in Flutter.
The package includes nine presets, shaped paper, QR and Code 128 support,
pull-to-tear interaction, confetti, sound, and PNG capture.

> `receipt_printer` is a UI package. It does not communicate with physical
> printers or process payments.

[Live Gallery](https://ariaramin.github.io/receipt_printer/) ·
[pub.dev](https://pub.dev/packages/receipt_printer) ·
[Usage guide](doc/usage.md) ·
[API documentation](https://pub.dev/documentation/receipt_printer/latest/)

## Install

Install the latest stable release from
[pub.dev](https://pub.dev/packages/receipt_printer):

```sh
flutter pub add receipt_printer
```

Or add version `1.0.2` directly to `pubspec.yaml`:

```yaml
dependencies:
  receipt_printer: ^1.0.2
```

Then import the package:

```dart
import 'package:receipt_printer/receipt_printer.dart';
```

Requires Dart 3.13 and Flutter 3.47 or newer.

## Quick start

```dart
ReceiptPrinter(
  preset: ReceiptPrinterPreset.classicThermal,
  child: ReceiptView(
    receipt: Receipt(
      title: 'Coffee Shop',
      items: const [
        ReceiptItem(title: 'Latte', quantityMillis: 2000, unitPrice: 450),
      ],
    ),
    formatter: ReceiptFormatter(currency: 'USD'),
  ),
)
```

Prices use integer minor units, so `450` means `$4.50` when the formatter uses
two decimal places. The package calculates the item subtotal; taxes, discounts,
and final totals remain under your control.

## Presets

Every preset includes a printer shell, paper style, typography, sample receipt,
and interaction defaults. Use a preset as-is or override only what you need.

| Classic Thermal | Modern | POS Counter |
| --- | --- | --- |
| ![Classic Thermal preset](test/goldens/preset_classicThermal.png) | ![Modern preset](test/goldens/preset_modern.png) | ![POS Counter preset](test/goldens/preset_posCounter.png) |
| `classicThermal` | `modern` | `posCounter` |
| Cinema Ticket | Discount Token | Kitchen Order |
| ![Cinema Ticket preset](test/goldens/preset_cinemaTicket.png) | ![Discount Token preset](test/goldens/preset_discountToken.png) | ![Kitchen Order preset](test/goldens/preset_kitchenOrder.png) |
| `cinemaTicket` | `discountToken` | `kitchenOrder` |
| Mobile Terminal | Parking Pass | Artisan Bakery |
| ![Mobile Terminal preset](test/goldens/preset_mobileTerminal.png) | ![Parking Pass preset](test/goldens/preset_parkingPass.png) | ![Artisan Bakery preset](test/goldens/preset_artisanBakery.png) |
| `mobileTerminal` | `parkingPass` | `artisanBakery` |

Select one with `ReceiptPrinterPreset.<name>`:

```dart
ReceiptPrinter(
  preset: ReceiptPrinterPreset.cinemaTicket,
  child: ReceiptView(
    receipt: ReceiptPrinterPreset.cinemaTicket.receipt,
  ),
)
```

## Customize a preset

Use `copyWith` to retain the preset defaults:

```dart
final preset = ReceiptPrinterPreset.modern;

ReceiptPrinter(
  preset: preset,
  paper: preset.paper.copyWith(
    bottomEdge: const ReceiptPaperEdge(
      shape: ReceiptPaperEdgeShape.deckled,
    ),
  ),
  receiptTheme: preset.theme.copyWith(
    backgroundColor: const Color(0xFFFFF3C4),
  ),
  child: ReceiptView(
    receipt: preset.receipt.copyWith(title: 'My café'),
    formatter: ReceiptFormatter(currency: 'USD'),
  ),
)
```

- `style` changes the printer housing.
- `paper` changes the sheet and its edges.
- `receiptTheme` changes paper color, ink, and typography.
- `interaction` changes pull-to-tear behavior.

## Pull to tear

```dart
final controller = ReceiptPrinterController();

ReceiptPrinter(
  controller: controller,
  preset: ReceiptPrinterPreset.classicThermal,
  interaction: ReceiptRipConfig.presets['snappy'],
  child: ReceiptView(receipt: receipt),
)
```

Users can drag the receipt or use Enter and Space. You can also call
`controller.ripReceipt()` and `controller.resetReceipt()`. Reduced-motion
preferences are respected automatically.

## Capture a PNG

After the widget has painted:

```dart
final receiptPng = await controller.captureReceipt();
final previewPng = await controller.capturePrinterPreview();
```

Capture uses explicit pixel and dimension limits. Dispose the controller when
its owner is removed.

## Optional effects

- `ReceiptConfettiConfig` adds confetti at separation.
- `ReceiptAudioConfig(enabled: true)` enables the bundled web tear sound.
- Native audio stays app-owned through `ReceiptAudioConfig.onPlay`.

Audio is off by default, and reduced motion suppresses particle movement.

## RTL and long receipts

Use `textDirection: TextDirection.rtl` and a Persian `ReceiptFormatter` for RTL
content. The bundled Vazirmatn font supports the default Persian presets.

Receipts use their natural content height. Put the printer inside your page's
outer scroll view for long content. Use `ReceiptView.scrollable` only when you
need an explicitly bounded lazy viewport.

## Gallery

The [interactive Gallery](https://ariaramin.github.io/receipt_printer/) lets you
edit printer, paper, receipt, and interaction settings and copy the matching
public Dart API.

Run it locally with:

```sh
cd example
flutter pub get --enforce-lockfile
flutter run -d chrome
```

Gallery edits stay in the browser session and receipt content is not uploaded.

## Documentation

- [Usage and troubleshooting](doc/usage.md)
- [Interaction, accessibility, audio, and capture](doc/interaction.md)
- [Validation](doc/validation.md)
- [GitHub Pages deployment](doc/github_pages_deployment.md)
- [Migration from older preset IDs](doc/migration_0_3.md)
- [Contributing](CONTRIBUTING.md)
- [Security policy](SECURITY.md)

## License

The package is available under the [MIT License](LICENSE). Bundled fonts retain
their [OFL notices](assets/README.md).
