"""Derive the Pages base href and optionally validate a release web artifact."""

import argparse
import json
import re
from pathlib import Path


def base_href(repository):
    if not re.fullmatch(r"[A-Za-z0-9-]+/[A-Za-z0-9_.-]+", repository):
        raise ValueError("Expected owner/repository")
    owner, name = repository.split("/")
    return "/" if name.lower() == f"{owner.lower()}.github.io" else f"/{name}/"


def verify_build(directory, base):
    html = (directory / "index.html").read_text()
    assert f'<base href="{base}">' in html, "Incorrect base href"
    assert "$FLUTTER_BASE_HREF" not in html, "Unprocessed Flutter template"
    assert "window.history" not in html, "Obsolete clean-route workaround"
    for name in (
        "flutter_bootstrap.js", "main.dart.js", "manifest.json", "favicon.png",
        "canvaskit/canvaskit.wasm", "assets/FontManifest.json",
        "assets/packages/receipt_printer/assets/paper-tear.wav",
    ):
        assert (directory / name).is_file(), f"Missing {name}"
    for font in json.loads((directory / "assets/FontManifest.json").read_text()):
        for face in font["fonts"]:
            assert (directory / "assets" / face["asset"]).is_file(), face["asset"]
    manifest = json.loads((directory / "manifest.json").read_text())
    assert manifest["start_url"] == "./" and manifest["scope"] == "./"
    for icon in manifest["icons"]:
        assert (directory / icon["src"]).is_file(), icon["src"]
    assert not (directory / "404.html").exists(), "Stale redirect in artifact"
    bootstrap = (directory / "flutter_bootstrap.js").read_text()
    assert bootstrap.rstrip().endswith("_flutter.loader.load();"), "Unexpected PWA registration"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("repository", help="GitHub owner/repository")
    parser.add_argument("--build-dir", type=Path)
    args = parser.parse_args()
    base = base_href(args.repository)
    if args.build_dir:
        verify_build(args.build_dir, base)
    print(base)
