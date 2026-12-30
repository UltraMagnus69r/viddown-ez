"""Locate yt-dlp/ffmpeg and run a download."""

from __future__ import annotations

import os
import shutil
import subprocess
from pathlib import Path
from typing import Callable
from urllib.parse import urlparse


def looks_like_video_url(value: str) -> bool:
    text = value.strip()
    parsed = urlparse(text)
    return parsed.scheme in {"http", "https"} and bool(parsed.netloc)


def extra_bin_dirs() -> list[Path]:
    home = Path.home()
    return [
        home / ".local" / "bin",
        Path("/usr/local/bin"),
        Path("/usr/bin"),
    ]


def find_binary(name: str) -> str | None:
    found = shutil.which(name)
    if found:
        return found
    for directory in extra_bin_dirs():
        candidate = directory / name
        if candidate.is_file() and os.access(candidate, os.X_OK):
            return str(candidate)
    return None


def tool_env() -> dict[str, str]:
    env = os.environ.copy()
    extras = [str(path) for path in extra_bin_dirs() if path.is_dir()]
    current = env.get("PATH", "")
    env["PATH"] = os.pathsep.join([*extras, current] if extras else [current])
    return env


def run_download(
    url: str,
    destination: str,
    *,
    on_log: Callable[[str], None] | None = None,
) -> None:
    if not looks_like_video_url(url):
        raise RuntimeError("Enter a full http:// or https:// video URL.")

    dest = Path(destination)
    if not dest.is_dir():
        raise RuntimeError(f"Destination folder does not exist: {destination}")

    ytdlp = find_binary("yt-dlp")
    if not ytdlp:
        raise RuntimeError(
            "yt-dlp was not found. Install it, then try again "
            "(Fedora: sudo dnf install yt-dlp)."
        )
    ffmpeg = find_binary("ffmpeg")
    if not ffmpeg:
        raise RuntimeError(
            "ffmpeg was not found. Install it so audio and video can be merged "
            "(Fedora: sudo dnf install ffmpeg-free)."
        )

    cmd = [
        ytdlp,
        "--newline",
        "--no-playlist",
        "--no-mtime",
        "--merge-output-format",
        "mp4",
        "--ffmpeg-location",
        str(Path(ffmpeg).parent),
        "-o",
        str(dest / "%(title).200B [%(id)s].%(ext)s"),
        url,
    ]

    if on_log:
        on_log("Using yt-dlp: " + ytdlp)
        on_log("Using ffmpeg: " + ffmpeg)

    proc = subprocess.Popen(
        cmd,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        bufsize=1,
        env=tool_env(),
    )
    assert proc.stdout is not None
    for line in proc.stdout:
        if on_log:
            on_log(line.rstrip())
    code = proc.wait()
    if code != 0:
        raise RuntimeError(f"Download failed (exit {code}). See the log for details.")
