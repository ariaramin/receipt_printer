"""Serve the release Gallery as static files, with optional Pages subpath."""

import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit


class GalleryHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, subpath="", **kwargs):
        self.prefix = f"/{subpath.strip('/')}" if subpath.strip("/") else ""
        super().__init__(*args, **kwargs)

    def send_head(self):
        path = urlsplit(self.path).path
        if self.prefix:
            if path in {"/", self.prefix}:
                self.send_response(302)
                self.send_header("Location", f"{self.prefix}/")
                self.end_headers()
                return None
            if not path.startswith(f"{self.prefix}/"):
                self.send_error(404)
                return None
            self.path = self.path[len(self.prefix):]
        return super().send_head()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=8765)
    parser.add_argument("--subpath", default="")
    args = parser.parse_args()
    web_root = Path(__file__).resolve().parent.parent / "example/build/web"
    if not (web_root / "index.html").is_file():
        parser.error("Build the Gallery with flutter build web --release first.")
    handler = partial(GalleryHandler, directory=str(web_root), subpath=args.subpath)
    server = ThreadingHTTPServer(("127.0.0.1", args.port), handler)
    prefix = f"/{args.subpath.strip('/')}" if args.subpath.strip("/") else ""
    print(f"Gallery: http://127.0.0.1:{args.port}{prefix}/", flush=True)
    server.serve_forever()
