#!/bin/bash
set -e

AGENT_NAME="LinGuard"
INSTALL_DIR="/opt/$AGENT_NAME"
SERVICE_FILE="/etc/systemd/system/$AGENT_NAME.service"
LOG_FILE="/var/log/$AGENT_NAME.log"

echo "[*] Installation de $AGENT_NAME..."

# Vérification root
if [ "$EUID" -ne 0 ]; then
  echo "[!] Ce script doit être lancé en root"
  exit 1
fi

# Création dossier agent
echo "[*] Création du dossier $INSTALL_DIR"
mkdir -p "$INSTALL_DIR"

# Copie des fichiers
echo "[*] Copie de l'agent"
cp agent.py "$INSTALL_DIR/"
chmod +x "$INSTALL_DIR/agent.py"

# Log file
echo "[*] Préparation du fichier de log"
touch "$LOG_FILE"
chmod 600 "$LOG_FILE"

# Installation du service systemd
echo "[*] Installation du service systemd"
cp rootguard.service "$SERVICE_FILE"

# Reload systemd
echo "[*] Rechargement de systemd"
systemctl daemon-reexec
systemctl daemon-reload

# Activation au boot
echo "[*] Activation du service"
systemctl enable "$AGENT_NAME"

# Démarrage
echo "[*] Démarrage du service"
systemctl start "$AGENT_NAME"

# Status
echo "[*] Statut du service:"
systemctl status "$AGENT_NAME" --no-pager

echo "[✔] Installation terminée avec succès"
