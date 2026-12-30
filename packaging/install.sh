#!/bin/sh
set -eu

PREFIX="${PREFIX:-/usr/local}"
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"

install -d "$PREFIX/bin" \
  "$PREFIX/share/viddown-ez" \
  "$PREFIX/share/applications" \
  "$PREFIX/share/icons/hicolor/scalable/apps"

install -m 755 "$ROOT/bin/viddown-ez" "$PREFIX/bin/viddown-ez"
rm -rf "$PREFIX/share/viddown-ez/viddown_ez"
cp -a "$ROOT/viddown_ez" "$PREFIX/share/viddown-ez/"
find "$PREFIX/share/viddown-ez" -name '__pycache__' -type d -exec rm -rf {} +
install -m 644 "$ROOT/share/applications/viddown-ez.desktop" "$PREFIX/share/applications/viddown-ez.desktop"
install -m 644 "$ROOT/share/icons/viddown-ez.svg" "$PREFIX/share/icons/hicolor/scalable/apps/viddown-ez.svg"

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$PREFIX/share/applications" >/dev/null 2>&1 || true
fi

echo "Installed VidDown EZ to $PREFIX"
echo "Run: viddown-ez"
