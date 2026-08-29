# Printer Gallery

The package's interactive Studio/playground lives here. It depends on the root
package through `path: ../`, so changes preview the current source.

```sh
flutter pub get --enforce-lockfile
flutter run -d chrome
```

Choose one of nine presets, edit Printer / Paper / Receipt / Interaction controls,
and copy the public Dart expression into your app. The Gallery opens at `/`;
`#/gallery` is an alias under the default hash routing strategy. There is no
in-app `/docs` route; read the [usage guide](../doc/usage.md).

Edits stay in memory. Copy before refreshing, resetting or switching presets.
There is no draft storage, upload or telemetry. The GitHub badge requests the
public star count and hides it on failure. Receipt content is never sent with it.

The preview scrolls outside the paper. Tab selects controls; arrow keys browse
presets. Tear/reset buttons complement the gesture. Audio is silent by default;
enable it and interact to hear the bundled web effect. Custom asset keys belong
to the consuming app, and native audio needs its own player callback.

Validation: `flutter test`, then
`flutter test .dart_tool/gallery_generated/parity_test.dart`. Use the pinned
Flutter 3.47.0 SDK. See [contributing](../CONTRIBUTING.md) for all checks and
[Pages deployment](../doc/github_pages_deployment.md) for production builds.

[Capture example](lib/capture_example.dart) demonstrates controller ownership and
PNG handling. It is a technical example, not a second product interface.
