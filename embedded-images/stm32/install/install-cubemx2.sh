#!/bin/bash
# CubeMX2: ST provides NO silent/unattended Linux installer (GUI-only Tauri app).
# We keep the binary + deps so `cubemx2-install` can run with DISPLAY if desired.
# For automation / containers, use classic CubeMX (`cubemx`) which IS installed unattended.
set -euo pipefail

mkdir -p /opt/st/installers
if ls /tmp/st-installers/stm32cubemx2* 1>/dev/null 2>&1; then
  cp /tmp/st-installers/stm32cubemx2* /opt/st/installers/
  chmod +x /opt/st/installers/stm32cubemx2* || true
  echo "CubeMX2 installer copied to /opt/st/installers (manual GUI install only — no silent mode from ST)."
  echo "Use classic: cubemx   |  optional GUI: cubemx2-install (needs DISPLAY + libwebkit2gtk)"
else
  echo "CubeMX2 installer not in cubeclt_download/ — skipping (classic CubeMX still available)."
fi
rm -rf /tmp/st-installers
