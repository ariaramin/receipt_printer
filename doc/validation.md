# Release validation — 29 August 2026

The package lives at the repository root. The Flutter Web Gallery in `example/`
uses the local package through `path: ../`, exposes nine presets, and uses hash
routing so it can run below a GitHub Pages project path.

## Local release gate

The release was checked with Flutter 3.47.0 stable and Dart 3.13.0:

- package and example dependency resolution passed;
- formatting and static analysis passed;
- all 72 package tests passed;
- all 8 Gallery tests passed, including generated public API pixel parity;
- the release web build for `/receipt_printer/` passed;
- the Pages artifact and project-path checks passed;
- the local static server tests passed, including real missing-file and clean-route
  404 behavior;
- `dart pub publish --dry-run` completed with zero warnings.

Stored screenshot goldens are authored and reviewed on macOS. Exact raster output
differs on Ubuntu even with bundled fonts, so GitHub Actions excludes tests tagged
`golden`. CI still runs every behavior test and the generated public API parity
test, whose reference and candidate images are rendered on the same runner.

To review stored goldens after a visual change, run:

```sh
flutter test --no-pub
cd example
flutter test --no-pub
```

## Deployment gate

`.github/workflows/deploy-gallery.yml` repeats formatting, analysis, behavior,
generated parity, Pages path, release build, and artifact checks before deploying.
The deploy job uses GitHub's `github-pages` environment and official Pages actions.

## Boundaries

This validation does not cover physical printer/device profiling, native audio
sessions, a screen-reader session, package publication to pub.dev, or a security
audit. The package is UI only; applications own payment logic and hardware
transport.
