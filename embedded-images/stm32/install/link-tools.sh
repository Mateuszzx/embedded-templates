#!/bin/bash
# Create PATH wrappers for CubeMX / CubeMX2 / CubeProgrammer / CLIs.
set -euo pipefail

# ---- STM32_Programmer_CLI ----
CLI=""
if [ -x /opt/st/stm32cubeprogrammer/bin/STM32_Programmer_CLI ]; then
  CLI=/opt/st/stm32cubeprogrammer/bin/STM32_Programmer_CLI
elif [ -x /opt/st/stm32cubeclt/STM32CubeProgrammer/bin/STM32_Programmer_CLI ]; then
  CLI=/opt/st/stm32cubeclt/STM32CubeProgrammer/bin/STM32_Programmer_CLI
else
  CLI="$(find /opt/st -name STM32_Programmer_CLI -type f 2>/dev/null | head -1 || true)"
fi
if [ -n "${CLI}" ]; then
  ln -sf "${CLI}" /usr/local/bin/STM32_Programmer_CLI
  cat > /usr/local/bin/programmer-cli <<EOF
#!/bin/bash
exec "${CLI}" "\$@"
EOF
  chmod +x /usr/local/bin/programmer-cli
fi

# ---- STM32CubeProgrammer GUI ----
GUI=""
if [ -x /opt/st/stm32cubeprogrammer/bin/STM32CubeProgrammer ]; then
  GUI=/opt/st/stm32cubeprogrammer/bin/STM32CubeProgrammer
else
  GUI="$(find /opt/st /usr/local /home /root -name STM32CubeProgrammer -type f 2>/dev/null | head -1 || true)"
fi
if [ -n "${GUI}" ]; then
  GUI_DIR="$(dirname "${GUI}")"
  cat > /usr/local/bin/STM32CubeProgrammer <<EOF
#!/bin/bash
cd "${GUI_DIR}" && exec ./STM32CubeProgrammer "\$@"
EOF
  cat > /usr/local/bin/cubeprogrammer <<EOF
#!/bin/bash
cd "${GUI_DIR}" && exec ./STM32CubeProgrammer "\$@"
EOF
  cat > /usr/local/bin/programmer <<EOF
#!/bin/bash
cd "${GUI_DIR}" && exec ./STM32CubeProgrammer "\$@"
EOF
  chmod +x /usr/local/bin/STM32CubeProgrammer /usr/local/bin/cubeprogrammer /usr/local/bin/programmer
else
  # Placeholder so the name exists and explains the situation
  cat > /usr/local/bin/cubeprogrammer <<'EOF'
#!/bin/bash
echo "STM32CubeProgrammer GUI is not installed in this image." >&2
echo "Rebuild with SetupSTM32CubeProgrammer_linux_64.zip in cubeclt_download/," >&2
echo "or use: STM32_Programmer_CLI / programmer-cli" >&2
exit 1
EOF
  chmod +x /usr/local/bin/cubeprogrammer
  ln -sf /usr/local/bin/cubeprogrammer /usr/local/bin/programmer
fi

# ---- ST-LINK GDB server ----
GDBS="$(find /opt/st/stm32cubeclt -name 'ST-LINK_gdbserver' -type f 2>/dev/null | head -1 || true)"
if [ -n "${GDBS}" ]; then
  ln -sf "${GDBS}" /usr/local/bin/ST-LINK_gdbserver
fi

# ---- STM32CubeMX (classic) ----
MX="$(find /opt/st/stm32cubemx /opt/st -name 'STM32CubeMX' -type f 2>/dev/null | head -1 || true)"
if [ -n "${MX}" ]; then
  # argv0 must stay STM32CubeMX — use a wrapper, not a renamed symlink
  ln -sf "${MX}" /usr/local/bin/STM32CubeMX
  MX_DIR="$(dirname "${MX}")"
  cat > /usr/local/bin/cubemx <<EOF
#!/bin/bash
cd "${MX_DIR}" && exec ./STM32CubeMX "\$@"
EOF
  chmod +x /usr/local/bin/cubemx
fi

# ---- STM32CubeMX2 ----
# ST: no silent install on Linux. Classic CubeMX is the supported in-image tool.
cat > /usr/local/bin/cubemx2-install <<'EOF'
#!/bin/bash
set -e
INST=$(ls /opt/st/installers/stm32cubemx2* 2>/dev/null | head -1)
if [ -z "$INST" ]; then
  echo "CubeMX2 installer not found under /opt/st/installers" >&2
  exit 1
fi
if ! ldconfig -p 2>/dev/null | grep -q libwebkit2gtk-4.1.so.0; then
  echo "Missing libwebkit2gtk-4.1 — rebuild the stm32 image (package libwebkit2gtk-4.1-0)." >&2
  exit 1
fi
echo "CubeMX2 has no silent installer (ST limitation). Launching GUI installer…"
echo "Prefer classic CubeMX in this image:  cubemx"
echo "Needs DISPLAY / xhost."
exec "$INST" "$@"
EOF
chmod +x /usr/local/bin/cubemx2-install
ln -sf /usr/local/bin/cubemx2-install /usr/local/bin/stm32cubemx2-installer

cat > /usr/local/bin/cubemx2 <<'EOF'
#!/bin/bash
set -e
for c in \
  /opt/st/stm32cubemx2/stm32cubemx2 \
  /home/dev/.local/share/STMicroelectronics/STM32CubeMX2*/stm32cubemx2* \
  /home/dev/.local/share/stm32cubemx2/stm32cubemx2
do
  # shellcheck disable=SC2086
  for match in $c; do
    if [ -x "$match" ]; then
      exec "$match" "$@"
    fi
  done
done
FOUND=$(find /opt/st /home/dev -type f \( -iname 'stm32cubemx2' -o -iname 'STM32CubeMX2' \) 2>/dev/null | head -1 || true)
if [ -n "$FOUND" ]; then
  exec "$FOUND" "$@"
fi
echo "CubeMX2 is not installed (ST has no silent Linux installer for Docker builds)." >&2
echo "Use classic CubeMX:  cubemx" >&2
echo "Or run with a display:  cubemx2-install" >&2
exit 1
EOF
chmod +x /usr/local/bin/cubemx2
