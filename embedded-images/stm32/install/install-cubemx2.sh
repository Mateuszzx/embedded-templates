#!/bin/bash
set -euo pipefail

mkdir -p /opt/st/installers
if ls /tmp/st-installers/stm32cubemx2* 1>/dev/null 2>&1; then
  cp /tmp/st-installers/stm32cubemx2* /opt/st/installers/
  chmod +x /opt/st/installers/stm32cubemx2* || true
  echo "CubeMX2 installer stored under /opt/st/installers (run with DISPLAY to install)"
fi
rm -rf /tmp/st-installers
