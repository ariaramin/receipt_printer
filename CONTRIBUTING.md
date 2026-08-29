# Contributing

Keep money, formatting, paper layout, interaction and device transport separate.
This repository provides UI, not a hardware driver. Reuse the public renderer in
the Gallery, preserve directional layouts and keep parent-owned printer stages.

## Local checks

Use **Flutter 3.47.0 stable / Dart 3.13.0**, matching the workflow. From the root:

```sh
flutter pub get --no-example
cd example
flutter pub get --enforce-lockfile
cd ..
dart format --output=none --set-exit-if-changed lib test example/lib example/test example/integration_test example/test_driver
flutter analyze --no-pub
flutter test --no-pub
cd example
flutter analyze --no-pub
flutter test --no-pub
flutter test --no-pub .dart_tool/gallery_generated/parity_test.dart
flutter build web --release --no-web-resources-cdn --base-href /receipt_printer/
cd ..
python3 -m unittest discover -s tool -p 'test_*.py'
python3 tool/pages.py ariaramin/receipt_printer --build-dir example/build/web
```

The Gallery suite creates temporary public-API fixtures in
`example/.dart_tool/gallery_generated`. Run its parity test **after** the suite.
It compiles generated expressions and compares them with the live preview using
bundled fonts. Do not commit generated fixtures, build output or failure images.
Commit `example/pubspec.lock`; keep the library root lockfile untracked.

## Visual changes

Review every changed golden rather than regenerating until tests pass. Add a
behavioral assertion when a visual change affects interaction or layout.

```sh
flutter test --update-goldens test/golden_test.dart test/presets_test.dart
cd example
flutter test --update-goldens test/gallery_test.dart
```

Open the changed PNGs, inspect narrow layouts, Persian shaping, amount alignment,
large text and feed/tear states, then rerun without `--update-goldens`.
A new SDK or operating system can change rasterization; investigate before
accepting baselines. CI must still pass on its pinned Ubuntu toolchain.

## Pull requests and releases

Keep changes scoped and document compatibility impacts. Include exact commands,
environments and outcomes; say which checks were not run. Test disposal and
reduced motion for animations, and validate user-controlled values before use.
Use synthetic receipts; no secrets, personal data or real payment details.

For web changes, follow the [static subpath preview](doc/github_pages_deployment.md#local-production-preview).
For layout/paint changes, report profile-mode device measurements and limitations;
debug widget timings do not establish production performance.

Read the [release checklist](doc/release_checklist.md), [security policy](SECURITY.md)
and [Code of Conduct](CODE_OF_CONDUCT.md). Publication is a separate maintainer
action. Pushes to `main` deploy the Gallery after checks; CI never publishes to
pub.dev. Private security reporting must be enabled before public release.
