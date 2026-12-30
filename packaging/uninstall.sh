#!/bin/sh
set -eu

PREFIX="${PREFIX:-/usr/local}"

rm -f "$PREFIX/bin/viddown-ez"
rm -rf "$PREFIX/share/viddown-ez"
rm -f "$PREFIX/share/applications/viddown-ez.desktop"
rm -f "$PREFIX/share/icons/hicolor/scalable/apps/viddown-ez.svg"

echo "Removed VidDown EZ from $PREFIX"
