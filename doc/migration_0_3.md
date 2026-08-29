# Migrating to 0.3

- `ReceiptPrinter(preset: ...)` now installs shell, paper, receipt theme, rip and
  confetti defaults. An explicit style/configuration overrides the corresponding
  group. Use `preset.shell.copyWith(...)`, `preset.paper.copyWith(...)` and
  `preset.theme.copyWith(...)` for partial changes.
- The current collection has nine IDs: `classicThermal`, `modern`, `posCounter`,
  `cinemaTicket`, `discountToken`, `kitchenOrder`, `mobileTerminal`, `parkingPass`
  and `artisanBakery`. Earlier IDs outside that list were removed. Unknown IDs throw
  `FormatException`; migrate serialized references deliberately. `modern` now
  denotes the new minimal printer. Individual legacy style constructors remain.
- Without a preset, legacy defaults and explicit child themes are preserved.
- `Receipt.code` and `ReceiptCodeView` add real QR/Code 128 output. Existing
  `ReceiptBuilders.qrCode` / `barcode` slots remain supported.
- `ReceiptThemeData.sectionTitleStyle` distinguishes document and section titles;
  null preserves the earlier title-style behavior.
- `ReceiptPrinter.audio` defaults to silent. Web playback is included; native
  apps supply `ReceiptAudioConfig.onPlay`. Runtime dependencies now include
  `barcode_widget` and `web`, previously used only in the example.
- Gallery replaces Home, Studio and the duplicate example Gallery. `/gallery`
  redirects to `/`; old Studio routes and full-app source export are not retained.
  Old local draft formats are not imported. The Gallery does not persist data.
- Superseded local files are retained in `.legacy/pre-gallery` for recovery
  because this workspace has no Git history. They are excluded from analysis,
  publication and the active app. No code in that directory is executed.
