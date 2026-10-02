#!/bin/bash
set -euo pipefail

STM32CUBECLT_PATH="${STM32CUBECLT_PATH:-/opt/st/stm32cubeclt}"
mkdir -p /opt/st /tmp/clt

CLT_ZIP="$(ls /tmp/st-installers/stm32cubeclt_*.zip 2>/dev/null | head -1 || true)"
if [ -z "${CLT_ZIP}" ]; then
  echo "WARNING: CubeCLT zip missing — CLI/GDB server from CLT will be absent"
  mkdir -p "${STM32CUBECLT_PATH}"
  exit 0
fi

unzip -q "${CLT_ZIP}" -d /tmp/clt
INSTALLER="$(find /tmp/clt -maxdepth 2 \( -name '*.sh' -o -name '*.run' \) | head -1)"
test -n "${INSTALLER}"
chmod +x "${INSTALLER}"
echo "" | LICENSE_ALREADY_ACCEPTED=1 "${INSTALLER}"

INSTALL_DIR="$(find /opt -type d -name 'stm32cubeclt*' 2>/dev/null | grep -v st-install | head -1)"
test -n "${INSTALL_DIR}"
if [ "${INSTALL_DIR}" != "${STM32CUBECLT_PATH}" ]; then
  rm -rf "${STM32CUBECLT_PATH}"
  mv "${INSTALL_DIR}" "${STM32CUBECLT_PATH}"
fi

find "${STM32CUBECLT_PATH}" -type d \( \
    -iname documentation -o -iname doc -o -iname docs -o -iname examples -o -iname uninstaller \
  \) -exec rm -rf {} + 2>/dev/null || true
find "${STM32CUBECLT_PATH}" -type f \( \
    -name '*.pdf' -o -name '*.exe' -o -name '*.msi' -o -name '*.dmg' \
  \) -delete 2>/dev/null || true

echo "CubeCLT OK at ${STM32CUBECLT_PATH}"
rm -rf /tmp/clt
