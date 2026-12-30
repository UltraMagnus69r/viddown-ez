#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="1.0.0"
NAME="viddown-ez"
DIST="$ROOT/dist"
STAGE="$ROOT/.stage"
SRC_TAR="$NAME-$VERSION"

cd "$ROOT"
chmod +x bin/viddown-ez packaging/install.sh packaging/uninstall.sh packaging/AppRun scripts/build-packages.sh

rm -rf "$DIST" "$STAGE" "$ROOT/.rpmbuild" "$ROOT/.debroot" "$ROOT/.pkgroot" "$ROOT/AppDir"
mkdir -p "$DIST" "$STAGE/$SRC_TAR"

copy_source() {
  local dest="$1"
  mkdir -p "$dest/bin" "$dest/share/applications" "$dest/share/icons" "$dest/viddown_ez"
  cp -a "$ROOT/viddown_ez/." "$dest/viddown_ez/"
  find "$dest/viddown_ez" -name '__pycache__' -type d -exec rm -rf {} +
  cp "$ROOT/bin/viddown-ez" "$dest/bin/viddown-ez"
  cp "$ROOT/share/applications/viddown-ez.desktop" "$dest/share/applications/"
  cp "$ROOT/share/icons/viddown-ez.svg" "$dest/share/icons/"
  cp "$ROOT/LICENSE" "$ROOT/README.md" "$dest/"
  cp "$ROOT/packaging/install.sh" "$ROOT/packaging/uninstall.sh" "$dest/"
  chmod +x "$dest/bin/viddown-ez" "$dest/install.sh" "$dest/uninstall.sh"
}

copy_source "$STAGE/$SRC_TAR"

# .tar and .zst
tar -cf "$DIST/$NAME-$VERSION.tar" -C "$STAGE" "$SRC_TAR"
tar --zstd -cf "$DIST/$NAME-$VERSION.tar.zst" -C "$STAGE" "$SRC_TAR"
cp "$DIST/$NAME-$VERSION.tar.zst" "$DIST/$NAME-$VERSION.zst"

# source tarball for rpmbuild
tar -czf "$STAGE/$NAME-$VERSION.tar.gz" -C "$STAGE" "$SRC_TAR"

# RPM
mkdir -p "$ROOT/.rpmbuild"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
cp "$STAGE/$NAME-$VERSION.tar.gz" "$ROOT/.rpmbuild/SOURCES/"
cp "$ROOT/packaging/viddown-ez.spec" "$ROOT/.rpmbuild/SPECS/"
rpmbuild --define "_topdir $ROOT/.rpmbuild" -bb "$ROOT/.rpmbuild/SPECS/viddown-ez.spec"
find "$ROOT/.rpmbuild/RPMS" -name '*.rpm' -exec cp {} "$DIST/" \;

# DEB
DEBROOT="$ROOT/.debroot"
mkdir -p "$DEBROOT/DEBIAN" \
  "$DEBROOT/usr/bin" \
  "$DEBROOT/usr/share/viddown-ez" \
  "$DEBROOT/usr/share/applications" \
  "$DEBROOT/usr/share/icons/hicolor/scalable/apps" \
  "$DEBROOT/usr/share/doc/$NAME"
cp "$ROOT/bin/viddown-ez" "$DEBROOT/usr/bin/viddown-ez"
chmod 755 "$DEBROOT/usr/bin/viddown-ez"
cp -a "$ROOT/viddown_ez" "$DEBROOT/usr/share/viddown-ez/"
find "$DEBROOT/usr/share/viddown-ez" -name '__pycache__' -type d -exec rm -rf {} +
cp "$ROOT/share/applications/viddown-ez.desktop" "$DEBROOT/usr/share/applications/"
cp "$ROOT/share/icons/viddown-ez.svg" "$DEBROOT/usr/share/icons/hicolor/scalable/apps/"
cp "$ROOT/README.md" "$ROOT/LICENSE" "$DEBROOT/usr/share/doc/$NAME/"
cat > "$DEBROOT/DEBIAN/control" <<EOF
Package: viddown-ez
Version: $VERSION
Section: video
Priority: optional
Architecture: all
Depends: python3, python3-tk, yt-dlp, ffmpeg
Maintainer: VidDown EZ <viddown-ez@localhost>
Description: Simple URL video downloader
 Paste a video URL, choose a destination folder, and download with yt-dlp.
 ffmpeg is used to merge audio and video.
EOF
dpkg-deb --root-owner-group --build "$DEBROOT" "$DIST/${NAME}_${VERSION}_all.deb"

# Arch .pkg / .pkg.tar.zst
PKGROOT="$ROOT/.pkgroot"
mkdir -p "$PKGROOT/usr/bin" \
  "$PKGROOT/usr/share/viddown-ez" \
  "$PKGROOT/usr/share/applications" \
  "$PKGROOT/usr/share/icons/hicolor/scalable/apps" \
  "$PKGROOT/usr/share/licenses/$NAME"
cp "$ROOT/bin/viddown-ez" "$PKGROOT/usr/bin/viddown-ez"
chmod 755 "$PKGROOT/usr/bin/viddown-ez"
cp -a "$ROOT/viddown_ez" "$PKGROOT/usr/share/viddown-ez/"
find "$PKGROOT/usr/share/viddown-ez" -name '__pycache__' -type d -exec rm -rf {} +
cp "$ROOT/share/applications/viddown-ez.desktop" "$PKGROOT/usr/share/applications/"
cp "$ROOT/share/icons/viddown-ez.svg" "$PKGROOT/usr/share/icons/hicolor/scalable/apps/"
cp "$ROOT/LICENSE" "$PKGROOT/usr/share/licenses/$NAME/LICENSE"
SIZE="$(du -sb "$PKGROOT" | awk '{print $1}')"
BUILDDATE="$(date +%s)"
cat > "$PKGROOT/.PKGINFO" <<EOF
pkgname = viddown-ez
pkgbase = viddown-ez
pkgver = ${VERSION}-1
pkgdesc = Simple URL video downloader
url = https://github.com/UltraMagnus69r/viddown-ez
builddate = $BUILDDATE
packager = VidDown EZ
size = $SIZE
arch = any
license = MIT
depend = python
depend = tk
depend = yt-dlp
depend = ffmpeg
EOF
tar --zstd -cf "$DIST/${NAME}-${VERSION}-1-any.pkg.tar.zst" -C "$PKGROOT" .PKGINFO usr
cp "$DIST/${NAME}-${VERSION}-1-any.pkg.tar.zst" "$DIST/${NAME}-${VERSION}.pkg"

# AppImage
APPDIR="$ROOT/AppDir"
mkdir -p "$APPDIR/usr/bin" \
  "$APPDIR/usr/share/viddown-ez" \
  "$APPDIR/usr/share/applications" \
  "$APPDIR/usr/share/icons/hicolor/scalable/apps"
cp "$ROOT/packaging/AppRun" "$APPDIR/AppRun"
chmod +x "$APPDIR/AppRun"
cp "$ROOT/bin/viddown-ez" "$APPDIR/usr/bin/viddown-ez"
chmod 755 "$APPDIR/usr/bin/viddown-ez"
cp -a "$ROOT/viddown_ez" "$APPDIR/usr/share/viddown-ez/"
find "$APPDIR/usr/share/viddown-ez" -name '__pycache__' -type d -exec rm -rf {} +
cp "$ROOT/share/applications/viddown-ez.desktop" "$APPDIR/viddown-ez.desktop"
cp "$ROOT/share/applications/viddown-ez.desktop" "$APPDIR/usr/share/applications/"
cp "$ROOT/share/icons/viddown-ez.svg" "$APPDIR/viddown-ez.svg"
cp "$ROOT/share/icons/viddown-ez.svg" "$APPDIR/usr/share/icons/hicolor/scalable/apps/"
# PNG is more reliable for AppImage tooling
if command -v magick >/dev/null 2>&1; then
  magick -background none "$ROOT/share/icons/viddown-ez.svg" -resize 256x256 "$APPDIR/viddown-ez.png"
elif command -v convert >/dev/null 2>&1; then
  convert -background none "$ROOT/share/icons/viddown-ez.svg" -resize 256x256 "$APPDIR/viddown-ez.png"
fi

TOOLS="$ROOT/.tools"
mkdir -p "$TOOLS"
APPIMAGETOOL="$TOOLS/appimagetool-x86_64.AppImage"
if [[ ! -x "$APPIMAGETOOL" ]]; then
  curl -fsSL -o "$APPIMAGETOOL" \
    "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage"
  chmod +x "$APPIMAGETOOL"
fi

export ARCH=x86_64
if [[ -e /dev/fuse ]]; then
  "$APPIMAGETOOL" "$APPDIR" "$DIST/VidDown_EZ-${VERSION}-x86_64.AppImage" \
    || "$APPIMAGETOOL" --appimage-extract-and-run "$APPDIR" "$DIST/VidDown_EZ-${VERSION}-x86_64.AppImage"
else
  "$APPIMAGETOOL" --appimage-extract-and-run "$APPDIR" "$DIST/VidDown_EZ-${VERSION}-x86_64.AppImage"
fi
chmod +x "$DIST/VidDown_EZ-${VERSION}-x86_64.AppImage"

echo
echo "Built packages:"
ls -lh "$DIST"
