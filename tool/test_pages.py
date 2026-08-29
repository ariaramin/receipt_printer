"""Checks for Pages base paths and honest static-hosting preview behavior."""

import tempfile
import threading
import unittest
from functools import partial
from http.client import HTTPConnection
from http.server import ThreadingHTTPServer
from pathlib import Path

from pages import base_href
from serve_gallery import GalleryHandler


class PagesTest(unittest.TestCase):
    def test_repository_paths(self):
        for repo, expected in {
            "Aria/My-Receipt_UI": "/My-Receipt_UI/",
            "Aria/aria.github.io": "/",
            "Aria/ARIA.GITHUB.IO": "/",
            "Aria/other.github.io": "/other.github.io/",
        }.items():
            with self.subTest(repo=repo):
                self.assertEqual(base_href(repo), expected)
        with self.assertRaises(ValueError):
            base_href("owner/repo/extra")

    def test_static_subpath_and_missing_assets(self):
        with tempfile.TemporaryDirectory() as directory:
            Path(directory, "index.html").write_text("Gallery")
            handler = partial(GalleryHandler, directory=directory, subpath="My-Receipt_UI")
            with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
                thread = threading.Thread(target=server.serve_forever)
                thread.start()
                try:
                    for path, status in {
                        "/My-Receipt_UI": 302,
                        "/My-Receipt_UI/": 200,
                        "/My-Receipt_UI/index.html": 200,
                        "/My-Receipt_UI/missing.png": 404,
                        "/My-Receipt_UI/gallery": 404,
                        "/assets/missing.png": 404,
                    }.items():
                        with self.subTest(path=path):
                            connection = HTTPConnection(*server.server_address)
                            try:
                                connection.request("GET", path)
                                self.assertEqual(connection.getresponse().status, status)
                            finally:
                                connection.close()
                finally:
                    server.shutdown()
                    thread.join()


if __name__ == "__main__":
    unittest.main()
