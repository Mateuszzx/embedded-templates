#!/bin/bash
# Create PATH wrappers for CubeProgrammer / CLIs.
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
