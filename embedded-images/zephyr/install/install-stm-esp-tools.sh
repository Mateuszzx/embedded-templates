#!/bin/bash
# Put Zephyr SDK host tools (openocd, …) on PATH for STM32 / generic boards.
set -euo pipefail

SDK="${ZEPHYR_SDK_INSTALL_DIR:-/opt/toolchains/zephyr-sdk-1.0.1}"
HOSTBIN="$SDK/hosttools/sysroots/x86_64-pokysdk-linux/usr/bin"

if [[ ! -d "$HOSTBIN" ]]; then
  echo "SDK hosttools not found at $HOSTBIN" >&2
  exit 1
fi

cat >/etc/profile.d/zephyr-sdk-hosttools.sh <<EOF
export PATH="${HOSTBIN}:\${PATH}"
EOF

# Also for non-login shells / west
ln -sfn "$HOSTBIN/openocd" /usr/local/bin/openocd 2>/dev/null || true

# apt openocd as fallback (harmless if present)
if command -v apt-get >/dev/null; then
  apt-get update && apt-get install -y --no-install-recommends openocd \
    && rm -rf /var/lib/apt/lists/* || true
fi

command -v openocd && openocd --version | head -1
echo "STM/OpenOCD helpers ready (esptool already in zephyr-build Python venv)"
