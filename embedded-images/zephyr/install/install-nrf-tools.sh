#!/bin/bash
# Nordic flash tools: nrfutil (+ device command). J-Link is installed separately.
set -euo pipefail

NRFUTIL_URL="${NRFUTIL_URL:-https://files.nordicsemi.com/artifactory/swtools/external/nrfutil/executables/x86_64-unknown-linux-gnu/nrfutil}"
# Shared install root so USER=dev can see packages installed at image build time
export NRFUTIL_HOME=/opt/nordic/nrfutil
install -d /usr/local/bin "$NRFUTIL_HOME"

echo "Downloading nrfutil…"
curl -fsSL -A 'Mozilla/5.0' -o /usr/local/bin/nrfutil "$NRFUTIL_URL"
chmod +x /usr/local/bin/nrfutil
nrfutil --version

nrfutil install device --force
nrfutil install nrf5sdk-tools --force || true

# Non-root (dev) must write logs/cache here
chmod -R a+rwX "$NRFUTIL_HOME"

nrfutil list || true
echo "nRF tools in NRFUTIL_HOME=$NRFUTIL_HOME"
