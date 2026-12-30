"""GO stays disabled until a URL and destination are both set."""

from __future__ import annotations

import os
import unittest

from viddown_ez.downloader import looks_like_video_url


class UrlTests(unittest.TestCase):
    def test_accepts_http_urls(self) -> None:
        self.assertTrue(looks_like_video_url("https://www.youtube.com/watch?v=jNQXAC9IVRw"))
        self.assertTrue(looks_like_video_url("https://www.tiktok.com/@user/video/1"))
        self.assertTrue(looks_like_video_url("https://www.instagram.com/reel/abc/"))

    def test_rejects_incomplete_values(self) -> None:
        self.assertFalse(looks_like_video_url(""))
        self.assertFalse(looks_like_video_url("youtube.com/watch?v=abc"))
        self.assertFalse(looks_like_video_url("not a url"))


@unittest.skipUnless(os.environ.get("DISPLAY") or os.environ.get("WAYLAND_DISPLAY"), "needs a display")
class GuiGatingTests(unittest.TestCase):
    def test_go_requires_url_and_destination(self) -> None:
        from viddown_ez.app import VidDownApp

        app = VidDownApp()
        app.withdraw()
        try:
            self.assertEqual(str(app.go_btn["state"]), "disabled")
            app.url_var.set("https://example.com/video")
            app.update_idletasks()
            self.assertEqual(str(app.go_btn["state"]), "disabled")
            app._destination = "/tmp"
            app._refresh_go()
            self.assertEqual(str(app.go_btn["state"]), "normal")
            app.url_var.set("nope")
            app.update_idletasks()
            self.assertEqual(str(app.go_btn["state"]), "disabled")
        finally:
            app.destroy()


if __name__ == "__main__":
    unittest.main()
