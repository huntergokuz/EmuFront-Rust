#!/bin/sh
# Build the Linux release tarball for EmuFront Rust.
#
# Stages the release binary with the docs a Linux user needs
# and packs dist/EmuFrontRust-<version>-linux-x86_64.tar.gz.
# The tarball contains NO emulators and NO ROMs — EmuFront
# only points at and launches the user's own installs.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$ROOT"

VERSION=$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -1)
NAME="EmuFrontRust-${VERSION}-linux-x86_64"
STAGE="dist/$NAME"

echo "== cargo build --release =="
cargo build --release

rm -rf "$STAGE"
mkdir -p "$STAGE"

cp target/release/EmuFrontRust "$STAGE/"
cp README.md LICENSE THIRD-PARTY-NOTICES.md "$STAGE/"
cp packaging/linux/emufront.desktop "$STAGE/"
cp packaging/linux/DEPENDENCIES.txt "$STAGE/"

cat > "$STAGE/README-LINUX.txt" <<EOF
EmuFront Rust $VERSION — Linux build
=====================================

Run ./EmuFrontRust. See DEPENDENCIES.txt for the system
libraries it needs (libxkbcommon-x11 is the one hard
requirement; 7z and zenity unlock the download-unpacking
and file-picker features).

To add a menu entry, copy emufront.desktop into
~/.local/share/applications/ and adjust its Exec= line to
the full path of the EmuFrontRust binary.

This package contains no emulators and no game ROMs.
EmuFront only points at the emulators you already have
installed (or, at your request, downloads one from its
official site as its own standalone install) and launches
your own games. RetroArch itself is updated by your
distro's package manager on Linux; EmuFront leaves the
install untouched.
EOF

tar -czf "dist/$NAME.tar.gz" -C dist "$NAME"
echo "== wrote dist/$NAME.tar.gz =="
ls -la "dist/$NAME.tar.gz"
