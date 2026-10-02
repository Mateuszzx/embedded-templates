#!/bin/bash
# Unattended STM32CubeMX install (ST UM1718: pass ABSOLUTE path to auto-install.xml).
set -euo pipefail

STM32CUBEMX_PATH="${STM32CUBEMX_PATH:-/opt/st/stm32cubemx}"
XML_ABS="/opt/st-install-scripts/auto-install-cubemx.xml"
mkdir -p /tmp/mx /opt/st

MX_ZIP="$(ls /tmp/st-installers/SetupSTM32CubeMX-*.zip 2>/dev/null | head -1 || true)"
if [ -z "${MX_ZIP}" ]; then
  echo "WARNING: CubeMX zip missing"
  mkdir -p "${STM32CUBEMX_PATH}"
  exit 0
fi

unzip -q "${MX_ZIP}" -d /tmp/mx
SETUP="$(find /tmp/mx -maxdepth 1 -type f -name 'SetupSTM32CubeMX*' ! -name '*.html' | head -1)"
test -n "${SETUP}"
chmod +x "${SETUP}"
cd /tmp/mx

echo ">>> CubeMX auto-install: ${SETUP} ${XML_ABS}"
set +e
"${SETUP}" "${XML_ABS}"
rc=$?
set -e
echo ">>> auto-install exit=${rc}"

cubemx_found() {
  [ -x "${STM32CUBEMX_PATH}/STM32CubeMX" ] && return 0
  [ -n "$(find /opt/st /root /usr/local /home -name STM32CubeMX -type f 2>/dev/null | head -1)" ] && return 0
  return 1
}

if ! cubemx_found; then
  echo ">>> Trying console mode with scripted answers…"
  # Interactive console flow (welcome → license → path → confirm → finish)
  # Empty line accepts default install path when prompted.
  ANSWERS="$(mktemp)"
  cat > "${ANSWERS}" <<'EOF'
1
1
/opt/st/stm32cubemx
Y
1
1
1
1
EOF
  set +e
  if [ -x ./jre/bin/java ]; then
    ./jre/bin/java -jar "$(basename "${SETUP}")" console < "${ANSWERS}"
    rc=$?
  else
    "${SETUP}" console < "${ANSWERS}"
    rc=$?
  fi
  set -e
  rm -f "${ANSWERS}"
  echo ">>> console exit=${rc}"
fi

if ! cubemx_found; then
  FOUND="$(find /opt/st /root /usr/local /home -type d -iname 'STM32CubeMX*' 2>/dev/null | head -1 || true)"
  if [ -n "${FOUND}" ]; then
    ln -sfn "${FOUND}" "${STM32CUBEMX_PATH}"
  fi
fi

if ! cubemx_found; then
  echo "ERROR: STM32CubeMX install failed"
  ls -la /tmp/mx || true
  find /opt /root /usr/local -iname '*cubemx*' 2>/dev/null | head -40 || true
  exit 1
fi

# Normalize path
if [ ! -x "${STM32CUBEMX_PATH}/STM32CubeMX" ]; then
  BIN="$(find /opt/st /root /usr/local /home -name STM32CubeMX -type f 2>/dev/null | head -1)"
  DIR="$(dirname "${BIN}")"
  if [ "${DIR}" != "${STM32CUBEMX_PATH}" ]; then
    rm -rf "${STM32CUBEMX_PATH}"
    ln -sfn "${DIR}" "${STM32CUBEMX_PATH}"
  fi
fi

echo "CubeMX OK at ${STM32CUBEMX_PATH}"
rm -rf /tmp/mx
