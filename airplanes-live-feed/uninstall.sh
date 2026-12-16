#!/bin/bash
set -euo pipefail
echo ">> Removing Airplanes.live services..."

sudo_cmd() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        echo "Error: sudo is required but not available."
        exit 1
    fi
}

if [ -f "/usr/local/share/airplanes/uninstall.sh" ]; then
    sudo_cmd bash /usr/local/share/airplanes/uninstall.sh
else
    sudo_cmd systemctl disable --now airplanes-feed
    sudo_cmd systemctl disable --now airplanes-mlat
    echo ">> Services disabled manually."
fi
