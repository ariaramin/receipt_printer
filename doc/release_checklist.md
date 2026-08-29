# Release checklist

- Run formatting, analysis, package tests, Gallery tests, generated pixel parity,
  Gallery web build and `dart pub publish --dry-run`.
- Inspect the nine preset goldens and desktop/mobile screenshots with real fonts.
- Verify keyboard focus, text scaling, RTL, rip/reset and browser audio.
- Verify package ownership, repository URLs and name availability; this workspace
  has no Git metadata and the configured remote is not evidence of ownership.
- Review the breaking preset-ID migration and new runtime dependencies.
- Confirm license notices and screenshot metadata in the publication archive.
- Validate native audio using the consuming app's player adapter. Browser audio
  support does not imply native playback support.
- Profile physical devices separately. No FPS claim follows from widget tests.
- Publish or deploy only with explicit maintainer authorization.

See `validation.md` for this checkout's executed checks and remaining limits.
