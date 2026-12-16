#!/bin/bash
set -euo pipefail
CONFIG_FILE="$HOME/.project_host_target"
if [ ! -f "$CONFIG_FILE" ]; then
    echo "ERROR: $CONFIG_FILE not found."
    echo "Create it containing the absolute path to the project root (one line)."
    exit 1
fi
PROJECT_ROOT="$(head -n 1 "$CONFIG_FILE")"
SCRIPT_DIR="$PROJECT_ROOT/unified-feed-manager"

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

echo ">> [1/3] Airplanes.live"
if ! systemctl is-active --quiet airplanes-feed; then
    curl -L -o /tmp/airplanes.sh https://raw.githubusercontent.com/airplanes-live/feed/main/install.sh
    sudo_cmd bash /tmp/airplanes.sh
fi
echo ">> [2/3] ADS-B Exchange"
if ! systemctl is-active --quiet adsbexchange-feed; then
    curl -L -o /tmp/axfeed.sh https://www.adsbexchange.com/feed.sh
    sudo_cmd bash /tmp/axfeed.sh
fi

echo ">> [3/3] FlightRadar24"
if ! command -v fr24feed &> /dev/null; then
    echo "Starting FR24 Installer. Select 'ModeS Beast TCP' -> '127.0.0.1' -> '30005'."
    sudo_cmd bash -c "$(wget -O - https://repo-feed.flightradar24.com/install_fr24_rpi.sh)"
fi
echo "Done."
