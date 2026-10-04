# ESP-IDF for interactive zsh
if [ -f "${IDF_PATH:-/opt/esp/idf}/export.sh" ]; then
  . "${IDF_PATH:-/opt/esp/idf}/export.sh" >/dev/null
fi
