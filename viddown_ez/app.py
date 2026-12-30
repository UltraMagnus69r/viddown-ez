"""Basic Tkinter window: URL box, Destination, GO."""

from __future__ import annotations

import threading
import tkinter as tk
from tkinter import filedialog, messagebox, scrolledtext

from viddown_ez import __version__
from viddown_ez.downloader import looks_like_video_url, run_download


class VidDownApp(tk.Tk):
    def __init__(self) -> None:
        super().__init__()
        self.title(f"VidDown EZ {__version__}")
        self.minsize(560, 380)
        self._destination: str | None = None
        self._busy = False

        pad = {"padx": 12, "pady": 6}

        tk.Label(self, text="Video URL").pack(anchor="w", **pad)
        self.url_var = tk.StringVar()
        self.url_var.trace_add("write", lambda *_: self._refresh_go())
        self.url_entry = tk.Entry(self, textvariable=self.url_var, width=72)
        self.url_entry.pack(fill="x", **pad)
        self.url_entry.focus_set()

        btn_row = tk.Frame(self)
        btn_row.pack(fill="x", **pad)

        self.dest_btn = tk.Button(
            btn_row, text="Destination", width=14, command=self._pick_destination
        )
        self.dest_btn.pack(side="left")

        self.go_btn = tk.Button(
            btn_row, text="GO", width=12, command=self._on_go, state=tk.DISABLED
        )
        self.go_btn.pack(side="left", padx=(8, 0))

        self.dest_label = tk.Label(
            self, text="No destination selected", anchor="w", fg="#555555"
        )
        self.dest_label.pack(fill="x", padx=12, pady=(0, 6))

        tk.Label(self, text="Log").pack(anchor="w", padx=12)
        self.log = scrolledtext.ScrolledText(self, height=12, state=tk.DISABLED)
        self.log.pack(fill="both", expand=True, padx=12, pady=(0, 12))

        self.bind("<Return>", lambda _event: self._on_go())

    def _log(self, msg: str) -> None:
        self.log.configure(state=tk.NORMAL)
        self.log.insert(tk.END, msg + "\n")
        self.log.see(tk.END)
        self.log.configure(state=tk.DISABLED)

    def can_go(self) -> bool:
        return (
            not self._busy
            and looks_like_video_url(self.url_var.get())
            and self._destination is not None
        )

    def _refresh_go(self) -> None:
        self.go_btn.configure(state=tk.NORMAL if self.can_go() else tk.DISABLED)

    def _pick_destination(self) -> None:
        path = filedialog.askdirectory(title="Choose download folder")
        if path:
            self._destination = path
            self.dest_label.configure(text=path, fg="#000000")
            self._refresh_go()

    def _on_go(self) -> None:
        if not self.can_go() or self._destination is None:
            return
        url = self.url_var.get().strip()
        dest = self._destination
        self._busy = True
        self.go_btn.configure(state=tk.DISABLED)
        self.dest_btn.configure(state=tk.DISABLED)
        self.url_entry.configure(state=tk.DISABLED)
        self._log(f"Starting: {url}")
        self._log(f"Destination: {dest}")

        def work() -> None:
            try:
                run_download(url, dest, on_log=lambda line: self.after(0, self._log, line))
                self.after(0, lambda: self._log("Download finished."))
                self.after(0, lambda: messagebox.showinfo("VidDown EZ", "Download finished."))
            except Exception as exc:  # noqa: BLE001 — surface the error in the UI
                self.after(0, lambda: self._log(f"Error: {exc}"))
                self.after(0, lambda: messagebox.showerror("VidDown EZ", str(exc)))
            finally:
                self.after(0, self._finish_job)

        threading.Thread(target=work, daemon=True).start()

    def _finish_job(self) -> None:
        self._busy = False
        self.url_entry.configure(state=tk.NORMAL)
        self.dest_btn.configure(state=tk.NORMAL)
        self._refresh_go()


def main() -> None:
    VidDownApp().mainloop()
