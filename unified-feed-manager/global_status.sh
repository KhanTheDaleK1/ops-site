#!/bin/bash
set -euo pipefail
echo "--- Service Status ---"
systemctl is-active airplanes-feed adsbexchange-feed piaware fr24feed || true
echo "--- Connections to Local Hub (30005) ---"
# ss(8) replaces deprecated netstat on modern Linux; -t = TCP, -n = numeric.
count="$(ss -tn 2>/dev/null | grep -c '127.0.0.1:30005' || true)"
# Count only ESTABLISHED sockets listening/connecting to the local hub.
established="$(ss -tn state established 2>/dev/null | grep -c '127.0.0.1:30005' || true)"
echo "${established:-0} clients connected (Target: 4)"
