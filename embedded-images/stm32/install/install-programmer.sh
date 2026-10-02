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

prog_gui() {
  find /opt/st /root /usr/local /home -name 'STM32CubeProgrammer' -type f 2>/dev/null | head -1
}

prog_cli() {
  find /opt/st /root /usr/local /home -name 'STM32_Programmer_CLI' -type f 2>/dev/null | head -1
}

echo ">>> CubeProgrammer auto-install: ${SETUP} ${XML_ABS}"
set +e
"${SETUP}" "${XML_ABS}" 2>&1 | tee /tmp/prog-auto.log
rc=${PIPESTATUS[0]}
set -e
echo ">>> auto-install exit=${rc}"

if [ -z "$(prog_gui)" ]; then
  echo ">>> Trying console mode…"
  ANSWERS="$(mktemp)"
  # welcome → license accept → path → confirm → shortcuts → install → finish
  cat > "${ANSWERS}" <<'EOF'
1
1
/opt/st/stm32cubeprogrammer
1
1
1
1
1
1
EOF
  set +e
  if [ -x ./jre/bin/java ]; then
    ./jre/bin/java -jar "$(basename "${SETUP}")" console < "${ANSWERS}" 2>&1 | tee /tmp/prog-console.log
  else
    "${SETUP}" console < "${ANSWERS}" 2>&1 | tee /tmp/prog-console.log
  fi
  set -e
  rm -f "${ANSWERS}"
fi

GUI="$(prog_gui || true)"
CLI="$(prog_cli || true)"

if [ -n "${GUI}" ]; then
  GUI_DIR="$(dirname "$(dirname "${GUI}")")"  # .../bin/STM32CubeProgrammer → install root
  if [ ! -d "${STM32CUBEPROG_PATH}/bin" ]; then
    mkdir -p /opt/st
    # If installer used a different path, symlink the install root
    ROOT="$(dirname "${GUI_DIR}")"
    if [ -d "${ROOT}/bin" ]; then
      ln -sfn "${ROOT}" "${STM32CUBEPROG_PATH}"
    elif [ -d "${GUI_DIR}" ] && [ "$(basename "${GUI_DIR}")" = "bin" ]; then
      ln -sfn "$(dirname "${GUI_DIR}")" "${STM32CUBEPROG_PATH}"
    fi
  fi
  echo "CubeProgrammer GUI OK: ${GUI}"
elif [ -n "${CLI}" ]; then
  echo "WARNING: CubeProgrammer GUI missing; CLI present at ${CLI}"
else
  echo "WARNING: CubeProgrammer install produced neither GUI nor new CLI (CLT CLI may still exist)"
  tail -50 /tmp/prog-auto.log 2>/dev/null || true
  tail -50 /tmp/prog-console.log 2>/dev/null || true
fi

rm -rf /tmp/prog
