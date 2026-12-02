#!/bin/sh
# Downloads the patched Meshtastic Linux daemon for Debian 13 ARM64.
# The release tag identifies the source commit and the checksum pins the binary.
set -eu

VERSION="meshzero-gnss-d5745e082"
SHA256="f601330a26b5a4055de1f23ef1d853dbdd4ed0ca504a9eba3062083365eaff89"
URL="https://github.com/omercaylan/meshtastic-firmware/releases/download/${VERSION}/meshtasticd-gnss-fast-arm64"

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OUT="$ROOT/third_party/meshtasticd/arm64"
if [ -x "$OUT/meshtasticd" ] && [ "$(cat "$OUT/VERSION" 2>/dev/null)" = "$VERSION" ] &&
    printf '%s  %s\n' "$SHA256" "$OUT/meshtasticd" | sha256sum -c --status; then
    echo "meshtasticd $VERSION already present"
    exit 0
fi

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
echo "Downloading meshtasticd $VERSION"
curl -fL --retry 3 -o "$WORK/meshtasticd" "$URL"
printf '%s  %s\n' "$SHA256" "$WORK/meshtasticd" | sha256sum -c -
mkdir -p "$OUT"
install -m 755 "$WORK/meshtasticd" "$OUT/meshtasticd"
echo "$VERSION" > "$OUT/VERSION"
echo "Installed $OUT/meshtasticd"
