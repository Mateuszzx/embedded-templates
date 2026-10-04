#!/bin/bash
# SEGGER J-Link (needed by nrfutil device / west flash -r jlink on Nordic DKs).
set -euo pipefail

JLINK_VERSION="${JLINK_VERSION:-V854}"
JLINK_URL="https://www.segger.com/downloads/jlink/JLink_Linux_${JLINK_VERSION}_x86_64.tgz"
DEST=/opt/SEGGER/JLink

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

echo "Downloading J-Link ${JLINK_VERSION}…"
curl -fsSL -A 'Mozilla/5.0' \
  -d 'accept_license_agreement=accepted&non_emb_ctr=confirmed&submit=Download+software' \
  -o "$tmpdir/jlink.tgz" "$JLINK_URL"

mkdir -p /opt/SEGGER
tar -xzf "$tmpdir/jlink.tgz" -C "$tmpdir"
# Archive contains a single versioned directory
src="$(find "$tmpdir" -maxdepth 1 -type d -name 'JLink_Linux_*' | head -1)"
rm -rf "$DEST"
mv "$src" "$DEST"

for b in JLinkExe JLinkGDBServer JLinkRTTClient; do
  ln -sfn "$DEST/$b" "/usr/local/bin/$b"
done

JLinkExe -CommanderScript /dev/null >/dev/null 2>&1 || true
echo "J-Link installed at $DEST"
