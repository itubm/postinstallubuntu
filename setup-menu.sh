#!/bin/bash

clear
echo "========================================="
echo "        UBUNTU SERVER AUTO SETUP         "
echo "========================================="
echo "Pilih menu instalasi:"
echo "1) Update System"
echo "2) Set Timezone (Asia/Jakarta)"
echo "3) Set Hostname"
echo "4) Set Static IP"
echo "5) Install Basic Tools"
echo "6) Enable SSH Root Login"
echo "7) Install Fail2Ban + Whitelist"
echo "8) Install aaPanel"
echo "9) Install Samba Public Share (helpdesk + wallpaper ubm)"
echo "10) Jalankan semua (FULL INSTALL)"
echo "0) Keluar"
echo "========================================="

read -p "Masukkan pilihan: " menu

update_system() {
    echo "[UPDATE] Updating system..."
    apt update && apt upgrade -y
}

set_timezone() {
    echo "[TIMEZONE] Setting timezone ke Asia/Jakarta..."
    timedatectl set-timezone Asia/Jakarta
}

set_hostname() {
    read -p "Masukkan hostname baru: " NEW_HOSTNAME
    hostnamectl set-hostname "$NEW_HOSTNAME"
    echo "[HOSTNAME] Hostname diubah ke $NEW_HOSTNAME"
}

set_ip() {
    read -p "Masukkan interface (contoh: ens18): " IFACE
    read -p "Masukkan IP static (contoh: 192.168.100.20): " STATIC_IP
    read -p "Masukkan Gateway (contoh: 192.168.100.2): " GATEWAY

NETPLAN_FILE="/etc/netplan/01-netcfg.yaml"

cat <<EOF > $NETPLAN_FILE
network:
  version: 2
  renderer: networkd
  ethernets:
    $IFACE:
      dhcp4: no
      addresses:
        - $STATIC_IP/24
      gateway4: $GATEWAY
      nameservers:
        addresses: [8.8.8.8, 1.1.1.1]
EOF

    netplan apply
    echo "[IP] IP berhasil disetel ke $STATIC_IP"
}

install_tools() {
    echo "[TOOLS] Installing basic tools..."
    apt install -y nano htop curl wget unzip git net-tools
}

enable_root_ssh() {
    echo "[SSH] Mengaktifkan PermitRootLogin yes..."
    sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
    sed -i 's/PermitRootLogin no/PermitRootLogin yes/' /etc/ssh/sshd_config
    systemctl restart ssh
}

install_fail2ban() {
    echo "[FAIL2BAN] Installing fail2ban..."
    apt install fail2ban -y

cat <<EOF > /etc/fail2ban/jail.local
[DEFAULT]
ignoreip = 127.0.0.1/8 192.168.100.0/24 103.123.98.101 103.150.114.49
bantime = 10m
maxretry = 5
EOF

    systemctl restart fail2ban
    echo "[FAIL2BAN] Fail2Ban aktif dan IP kantor di-whitelist."
}

install_aapanel() {
    echo "[AAPANEL] Instalasi aaPanel..."
    cd /root
    wget -O install.sh http://www.aapanel.com/script/install-ubuntu.sh
    bash install.sh
}

install_samba_public() {
    echo "[SAMBA] Installing Samba..."
    apt install samba -y

    mkdir -p "/temp/helpdesk"
    mkdir -p "/temp/wallpaper ubm"

    chmod -R 755 /temp

    cp /etc/samba/smb.conf /etc/samba/smb.conf.backup

cat <<EOF >> /etc/samba/smb.conf

[helpdesk]
   path = /temp/helpdesk
   browseable = yes
   read only = yes
   guest ok = yes

[wallpaper ubm]
   path = /temp/wallpaper ubm
   browseable = yes
   read only = yes
   guest ok = yes
EOF

    systemctl restart smbd
    echo "[SAMBA] Samba public share berhasil dibuat."
}

full_install() {
    update_system
    set_timezone
    set_hostname
    set_ip
    install_tools
    enable_root_ssh
    install_fail2ban
    install_samba_public

    read -p "Ingin install aaPanel juga? (y/n): " AAP
    if [[ "$AAP" == "y" ]]; then install_aapanel; fi
}

case $menu in
    1) update_system ;;
    2) set_timezone ;;
    3) set_hostname ;;
    4) set_ip ;;
    5) install_tools ;;
    6) enable_root_ssh ;;
    7) install_fail2ban ;;
    8) install_aapanel ;;
    9) install_samba_public ;;
    10) full_install ;;
    0) exit ;;
    *) echo "Pilihan tidak valid." ;;
esac

echo ""
echo "Selesai."
