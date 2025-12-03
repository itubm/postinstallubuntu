#!/bin/bash

# Installer utama yang menarik setup-menu.sh dari raw GitHub
echo "==============================================="
echo "  UBUNTU AUTO INSTALLER - by itubm"
echo "==============================================="
echo ""

RAW_URL="https://raw.githubusercontent.com/itubm/postinstallubuntu/main/setup-menu.sh"

echo "[INFO] Mengunduh installer..."
curl -s -O $RAW_URL

if [ ! -f setup-menu.sh ]; then
    echo "[ERROR] Gagal mengunduh setup-menu.sh"
    exit 1
fi

chmod +x setup-menu.sh

echo ""
echo "[INFO] Menjalankan setup-menu.sh..."
bash setup-menu.sh
