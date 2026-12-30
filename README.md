# VidDown EZ

Simple Linux video downloader. Paste a URL, pick a destination folder, click **GO**.

It uses [yt-dlp](https://github.com/yt-dlp/yt-dlp) to fetch the video and [ffmpeg](https://ffmpeg.org/) to merge audio and video. The site does not matter: YouTube, TikTok, Instagram Reels, and anything else yt-dlp supports.

**GO** stays disabled until both a video URL and a destination folder are set.

## Requirements

- Python 3 with Tkinter
- yt-dlp
- ffmpeg

On Fedora:

```bash
sudo dnf install python3 python3-tkinter yt-dlp ffmpeg-free
```

## Run from source

```bash
python3 -m viddown_ez
```

## Install

Build every package:

```bash
./scripts/build-packages.sh
```

Artifacts land in `dist/`.

| Format | File | Install |
| --- | --- | --- |
| Fedora / RPM | `viddown-ez-1.0.0-1.fc45.noarch.rpm` | `sudo dnf install ./viddown-ez-1.0.0-1.fc45.noarch.rpm` |
| Debian / Ubuntu | `viddown-ez_1.0.0_all.deb` | `sudo apt install ./viddown-ez_1.0.0_all.deb` |
| AppImage | `VidDown_EZ-1.0.0-x86_64.AppImage` | `chmod +x VidDown_EZ-1.0.0-x86_64.AppImage && ./VidDown_EZ-1.0.0-x86_64.AppImage` |
| Arch | `viddown-ez-1.0.0-1-any.pkg.tar.zst` | `sudo pacman -U viddown-ez-1.0.0-1-any.pkg.tar.zst` |
| tarball | `viddown-ez-1.0.0.tar` | `tar -xf viddown-ez-1.0.0.tar && sudo ./viddown-ez-1.0.0/install.sh` |
| zstd | `viddown-ez-1.0.0.tar.zst` | `tar --zstd -xf viddown-ez-1.0.0.tar.zst && sudo ./viddown-ez-1.0.0/install.sh` |

The Arch package is also copied to `viddown-ez-1.0.0.pkg` so a `.pkg` file is available. A bare `viddown-ez-1.0.0.zst` is the same zstd tarball.

The AppImage still needs host Python 3, Tkinter, yt-dlp, and ffmpeg.

## Usage

1. Paste a video URL.
2. Click **Destination** and choose a folder.
3. Click **GO**.

Files are saved as `Title [id].mp4` in the chosen folder.
