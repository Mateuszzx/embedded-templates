#!/bin/bash
# STM32 / generic flash helpers.
#   - OpenOCD comes from the Zephyr SDK host tools (already on PATH via the image ENV).
#   - STM32CubeProgrammer is copied in by the Dockerfile (cubeprog stage).
#   - st-flash comes from apt (stlink-tools); pyocd from the Python venv.
# This script only wires them up for non-login shells and verifies them.
set -euo pipefail

SDK="${ZEPHYR_SDK_INSTALL_DIR:?ZEPHYR_SDK_INSTALL_DIR not set}"
HOSTBIN="$SDK/hosttools/sysroots/x86_64-pokysdk-linux/usr/bin"
CUBEPROG=/opt/st/stm32cubeclt/STM32CubeProgrammer/bin

[[ -d "$HOSTBIN" ]]   || { echo "SDK hosttools not found at $HOSTBIN" >&2; exit 1; }
[[ -x "$CUBEPROG/STM32_Programmer_CLI" ]] || { echo "STM32CubeProgrammer missing at $CUBEPROG" >&2; exit 1; }

# Login shells (zsh/bash) and sudo/su sessions that reset PATH.
cat >/etc/profile.d/zephyr-flash-tools.sh <<EOF
export PATH="${HOSTBIN}:${CUBEPROG}:/opt/SEGGER/JLink:\${PATH}"
EOF

ln -sfn "$HOSTBIN/openocd" /usr/local/bin/openocd
ln -sfn "$CUBEPROG/STM32_Programmer_CLI" /usr/local/bin/STM32_Programmer_CLI

openocd --version 2>&1 | head -1
STM32_Programmer_CLI --version | grep -i version | head -1
echo "STM32 tools ready (openocd, STM32_Programmer_CLI, st-flash, pyocd)"
