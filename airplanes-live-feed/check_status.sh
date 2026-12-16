#!/bin/bash
set -euo pipefail

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
    if command -v sudo >/dev/null 2>&1; then
        SUDO="sudo"
    else
        echo "Warning: sudo not found; systemctl status may fail without it." >&2
    fi
fi

echo "--- Service Status ---"
${SUDO} systemctl status airplanes-feed --no-pager | head -n 5 || true
echo ""
echo "--- MLAT Status ---"
${SUDO} systemctl status airplanes-mlat --no-pager | head -n 5 || true
echo ""
echo "--- Network Connections ---"
# ss(8) replaces deprecated netstat on modern Linux; -t = TCP, -n = numeric, -p = process
# Use || true so pipefail does not abort this informational check.
if ss -tnp 2>/dev/null | grep -E '30004|31090' | grep -q 'ESTAB'; then
    echo ">> SUCCESS: Connected to Airplanes.live servers."
else
    echo ">> WARNING: No active connection found yet."
fi
