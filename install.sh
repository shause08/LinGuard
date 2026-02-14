#!/bin/bash
set -e

AGENT_NAME="linguard"
BASE_DIR="/opt/$AGENT_NAME"
MODULE_DIR="$BASE_DIR/modules"
CONFIG_DIR="$BASE_DIR/config"
LOG_DIR="$BASE_DIR/logs"

SERVICE_FILE="/etc/systemd/system/$AGENT_NAME.service"

echo "[*] Installation de LinGuard..."

# ---- Vérification root ----
if [ "$EUID" -ne 0 ]; then
  echo "[!] Lance ce script avec sudo"
  exit 1
fi

# ---- Création arborescence ----
echo "[*] Création des dossiers LinGuard..."

mkdir -p "$BASE_DIR"
mkdir -p "$MODULE_DIR"
mkdir -p "$CONFIG_DIR"
mkdir -p "$LOG_DIR"

# ---- Installation des fichiers ----
echo "[*] Copie des fichiers agent et modules..."

cp agent.py "$BASE_DIR/"
cp modules/netwatch.py "$MODULE_DIR/"
cp config/blocklist.txt "$CONFIG_DIR/"
cp logs/linguard.log "$LOG_DIR/"

chmod +x "$BASE_DIR/agent.py"

# ---- Permissions propres ----
echo "[*] Application des permissions..."

chown -R root:root "$BASE_DIR"
chmod -R 750 "$BASE_DIR"
chmod 640 "$LOG_DIR/linguard.log"

# ---- Installation du service systemd ----
echo "[*] Installation du service..."

cp linguard.service "$SERVICE_FILE"

systemctl daemon-reexec
systemctl daemon-reload

systemctl enable "$AGENT_NAME"
systemctl restart "$AGENT_NAME"

# ---- Vérification ----
echo "[*] Statut du service :"
systemctl status "$AGENT_NAME" --no-pager

echo ""
echo "[✔] LinGuard installé et actif"
