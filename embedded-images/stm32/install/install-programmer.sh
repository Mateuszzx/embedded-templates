#!/bin/bash
# Unattended STM32CubeProgrammer install (GUI + CLI).
# CubeCLT only ships the CLI; this installs the full GUI package.
set -euo pipefail

STM32CUBEPROG_PATH="${STM32CUBEPROG_PATH:-/opt/st/stm32cubeprogrammer}"
XML_ABS="/opt/st-install-scripts/auto-install-programmer.xml"
mkdir -p /tmp/prog /opt/st

PROG_ZIP="$(ls /tmp/st-installers/SetupSTM32CubeProgrammer*.zip 2>/dev/null | head -1 || true)"
if [ -z "${PROG_ZIP}" ]; then
  echo "WARNING: CubeProgrammer zip missing — GUI will be unavailable (CLI may still come from CubeCLT)"
  mkdir -p "${STM32CUBEPROG_PATH}"
  exit 0
fi

unzip -q "${PROG_ZIP}" -d /tmp/prog
SETUP="$(find /tmp/prog -maxdepth 1 -type f -name 'SetupSTM32CubeProgrammer*.linux' | head -1)"
test -n "${SETUP}"
chmod +x "${SETUP}"
cd /tmp/prog

echo ">>> CubeProgrammer auto-install: ${SETUP} ${XML_ABS}"
set +e
LICENSE_ALREADY_ACCEPTED=1 "${SETUP}" "${XML_ABS}" 2>&1 | tee /tmp/prog-auto.log
rc=${PIPESTATUS[0]}
set -e
echo ">>> auto-install exit=${rc}"

if [ -x "${STM32CUBEPROG_PATH}/bin/STM32CubeProgrammer" ]; then
  echo "CubeProgrammer GUI OK: ${STM32CUBEPROG_PATH}/bin/STM32CubeProgrammer"
elif GUI="$(find /opt /root /usr/local /home -name STM32CubeProgrammer -type f 2>/dev/null | head -1)"; then
  echo "CubeProgrammer GUI OK: ${GUI}"
  mkdir -p /opt/st
  ln -sfn "$(dirname "$(dirname "${GUI}")")" "${STM32CUBEPROG_PATH}"
else
  echo "ERROR: CubeProgrammer GUI missing after auto-install"
  tail -80 /tmp/prog-auto.log || true
  exit 1
fi

rm -rf /tmp/prog
