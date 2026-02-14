#!/bin/bash
set -e

AGENT_NAME="LinGuard"
INSTALL_DIR="/opt/$AGENT_NAME"
SERVICE_FILE="/etc/systemd/system/$AGENT_NAME.service"

systemctl stop "$AGENT_NAME" || true
systemctl disable "$AGENT_NAME" || true

rm -f "$SERVICE_FILE"
rm -rf "$INSTALL_DIR"
rm -f /var/log/$AGENT_NAME.log

systemctl daemon-reload

echo "[✔] LinGuard désinstallé"
