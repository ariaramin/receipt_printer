# Release-candidate validation — 29 August 2026

## Current architecture

The package lives at the repository root. Its single interactive Gallery is the
Flutter Web app in `example/`, using a local `path: ../` dependency. Nine public
presets and Gallery controls use the package renderer. Hash routing supports the
Pages subpath without server rewrites. Generated build output is ignored.

This checkout has no `.git` directory. The configured public GitHub endpoint
returned HTTP 404 and pub.dev returned no package record during this review, so
repository ownership, the default branch, live deployment and publication are
not verified.

## Checks completed

Before the final release edits:

- Flutter 3.47.0 stable / Dart 3.13.0 was verified locally.
- `flutter pub get` resolved the package and Gallery.
- `flutter test` passed 72 package tests.
- `cd example && flutter test` passed 7 Gallery tests.
- The existing generated API parity suite's earlier `cafe` failure was reproduced
  during audit and traced to incomplete test coverage; its generator/check now
  covers the actual Gallery preview and all custom panels.
- A release web build under `/receipt_printer/` succeeded and loaded in the in-app
  browser. Root and `#/gallery`, ticket selection, fonts/assets and responsive
  UI rendered; the console had no errors or warnings at inspection time.
- Pages Python tests passed when allowed to bind localhost, covering project/user
  site paths, mixed-case repository names, redirects and real missing-file 404s.
- The generated isometric banner is a valid 2172×724 RGB PNG.

Against the final source state:

- Direct Dart static analysis passed with `--fatal-infos` for both root and
  `example/`.
- Dart formatter processed 109 files; a clean rerun remains required because the
  first check formatted one final theme line.
- GitHub workflow/pubspec/issue YAML parsed; JSON, Python bytecode, immutable
  action pins and all local Markdown links validated.
- The current web artifact check correctly fails because the artifact predates
  the final no-service-worker bootstrap. Rebuild before deployment.

## Required reruns

Further elevated Flutter processes were rejected after the account usage limit
was reached. The following final-state checks therefore remain mandatory and are
also encoded in `.github/workflows/deploy-gallery.yml`:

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
flutter build web --release --no-pub --no-web-resources-cdn --base-href /receipt_printer/
cd ..
python3 tool/pages.py ariaramin/receipt_printer --build-dir example/build/web
python3 -m unittest discover -s tool -p 'test_*.py'
dart pub publish --dry-run
```

The Gallery screenshot goldens were updated for the nine-preset label and toolbar
font, then the global filled-button font was made explicit. Rerun/update only if
that final intended glyph change is the sole reviewed difference. Package preset
goldens were not changed by this release-polish work.

## Boundaries

No physical printer/device profiling, native audio session, screen-reader session,
live Pages deployment, GitHub-hosted Actions run, pub.dev publication or security
audit is claimed. Browser testing covered static release behavior, not every
control. The package remains UI only; payment logic and hardware transport are
application-owned.
