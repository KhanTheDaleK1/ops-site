#!/bin/bash
set -euo pipefail
echo ">> Preparing to install Airplanes.live feeder..."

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

# Check for curl
if ! command -v curl &> /dev/null; then
    echo ">> curl is missing. Installing..."
    sudo_cmd apt-get update && sudo_cmd apt-get install -y curl
fi

# Download and run the official install script
echo ">> Downloading official installer..."
INSTALL_SCRIPT="/tmp/airplanes_install.sh"
curl -L -o "$INSTALL_SCRIPT" https://raw.githubusercontent.com/airplanes-live/feed/main/install.sh

if [ -f "$INSTALL_SCRIPT" ]; then
    echo ">> Executing installer..."
    sudo_cmd bash "$INSTALL_SCRIPT"
    echo ">> Installation process finished."
else
    echo "ERROR: Failed to download installer."
    exit 1
fi
