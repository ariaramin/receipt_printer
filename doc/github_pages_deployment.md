# Gallery deployment on GitHub Pages

## Architecture

The package is at the repository root. The Flutter Web Gallery is in `example/`
and depends on `receipt_printer` via `path: ../`. No Melos or separate Studio
application is required.

`.github/workflows/deploy-gallery.yml` runs:

```text
pull request → format + analyze + tests + generated API parity → release build
main push    → same checks → Pages artifact → GitHub Pages deployment
```

Relevant source, asset, test, tool, manifest and workflow changes trigger `main`
builds. Pull requests always verify, including docs changes, without production
permissions. Documentation-only pushes do not rebuild the Gallery. Manual runs
also perform `dart pub publish --dry-run`; this never publishes a package.

Build and deployment are separate jobs. Only deployment gets `pages: write` and
`id-token: write`. It runs only on `main` after a successful build. Checkout does
not persist credentials. Actions are pinned to verified commit SHAs, with monthly
Dependabot update proposals. Concurrency cancels superseded production runs;
PR runs cannot cancel a production deployment.

Flutter **3.47.0 stable / Dart 3.13.0** preserves the existing CI version strategy.
The Gallery lockfile is committed and enforced. Update the SDK and lockfile
intentionally, then rerun all checks and review affected goldens. The library
root lockfile remains untracked, following library conventions.

## URL and one-time setup

The current `pubspec.yaml` names `ariaramin/receipt_printer`, so the expected URL is
[https://ariaramin.github.io/receipt_printer/](https://ariaramin.github.io/receipt_printer/).
On 29 August 2026, the unauthenticated GitHub repository endpoint returned 404.
That does not distinguish a private repository from a nonexistent one. This
checkout has no `.git` metadata, so ownership and the real default branch could
not be verified. The URL is a release target, not a verified deployed site.

Before publishing:

1. Create or confirm the **public** repository and its `main` branch. Confirm the
   repository/homepage/issue URLs in pubspec and the Gallery links match it.
2. In GitHub, set **Settings → Pages → Build and deployment → Source → GitHub Actions**.
3. Keep the `github-pages` environment restricted to `main` (allow PR checks but
   never production deployment from PRs). Push the reviewed source to `main`.
4. Open the URL emitted in the deployment job summary and environment link.

Manual deployment: **Actions → Gallery — Verify and deploy → Run workflow**, using
`main`. No PAT, custom domain, hosting secret, server or paid hosting is required.
Use a public repository with standard GitHub-hosted runners for the zero-cost
setup; private repository plans and quotas are outside that assumption.

## Base href and routing

`tool/pages.py` derives the path from `GITHUB_REPOSITORY`. A normal `owner/repo`
uses `/repo/`, preserving case, hyphens and underscores. Only the exact
`owner/owner.github.io` name (case-insensitive) uses `/`; another owner's
`.github.io`-suffixed repository still uses its project path.

Flutter substitutes `<base href="$FLUTTER_BASE_HREF">` at build time. The Gallery
uses Flutter's default **hash URL strategy**:

- `/receipt_printer/` opens the Gallery.
- `/receipt_printer/#/gallery` redirects to the Gallery.
- Unknown hash routes show a recovery link to the Gallery.

Fragments never reach the static server, so paste, refresh and browser history
work without rewrites or a `404.html` trampoline. Old clean `/gallery` or `/docs`
paths are not supported. There is no in-app docs route. Documentation is in the
repository and the API reference becomes available after pub.dev publication.

For a future custom domain hosted at `/`, change the build's base href and matching
artifact check together; no router rewrite is necessary. No domain is configured.

## Assets and caching

The release command uses `--no-web-resources-cdn`, serving CanvasKit alongside
fonts, icons and audio from the same Pages subdirectory. No remote font or renderer
CDN is required. The GitHub star badge independently requests public repository
metadata; failure leaves the count hidden and does not block the Gallery.

The custom `example/web/flutter_bootstrap.js` calls the supported Flutter loader
without service-worker settings. The SDK still emits a legacy worker file, but
the Gallery does not register it. This avoids opting into deprecated PWA caching
flags. The artifact check verifies that bootstrap and rejects stale 404 redirects. The web
manifest uses relative `start_url` and `scope`. Offline installation is not promised.
If an earlier deployment installed a service worker, unregister it for this site
and clear its site cache once. Pages controls HTTP cache headers; a hard refresh
may be needed after deployment.

## Local production preview

From the repository root (substitute your actual repository):

```sh
flutter pub get --no-example
cd example
flutter pub get --enforce-lockfile
flutter build web --release --no-web-resources-cdn --base-href /receipt_printer/
cd ..
python3 tool/pages.py ariaramin/receipt_printer --build-dir example/build/web
python3 -m unittest discover -s tool -p 'test_*.py'
python3 tool/serve_gallery.py --port 8899 --subpath receipt_printer
```

Open `http://127.0.0.1:8899/receipt_printer/` and `#/gallery`, then refresh.
Check preset selection, content editing, generated Dart, clipboard, tear/reset,
fonts and mobile layout. The local server returns actual 404s for missing files
and clean routes; it does not hide failures behind a development-server fallback.
For a user-site build, use `--base-href /` and omit `--subpath`.

## Troubleshooting

| Failure | Action |
| --- | --- |
| Blank page / assets 404 | Check generated base href and `example/build/web` artifact; run `tool/pages.py`. |
| Refresh on clean `/gallery` fails | Use `#/gallery`; Pages has no SPA rewrite rule. |
| Old UI after deployment | Verify deployed commit, hard refresh; unregister any legacy service worker. |
| Font or icon missing | Run artifact validation; retain bundled fonts and manifest assets. |
| Clipboard denied | Use HTTPS/localhost and a direct user click; allow browser clipboard access. |
| Audio silent | Enable sound and interact first; verify the bundled WAV request. |
| Pages not configured | Select GitHub Actions as the Pages source. |
| Pages permission error | Check deploy-job permissions and the environment's `main` branch policy. |
| Lockfile check fails | Resolve intentionally on Flutter 3.47.0 and commit `example/pubspec.lock`. |
| Golden mismatch on SDK update | Inspect rendered differences before deliberately updating baselines. |

References: [GitHub custom Pages workflows](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages),
[Flutter URL strategies](https://docs.flutter.dev/ui/navigation/url-strategies),
[Flutter web deployment](https://docs.flutter.dev/deployment/web).
