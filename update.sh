#!/usr/bin/env bash
# ==========================================================
# oN The Go - Remote OS Updater & GUI Transformer
# ==========================================================
set -e

echo "==> [1/6] Fixing User Account & Permissions..."
id -u onthego &>/dev/null || useradd -m -g users -G wheel,audio,video,input,storage -s /bin/bash onthego
passwd -d onthego
echo "onthego ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/onthego
chown -R onthego:users /home/onthego

echo "==> [2/6] Configuring Windows-Style Auto-Login..."
mkdir -p /etc/sddm.conf.d
cat << 'EOF' > /etc/sddm.conf.d/autologin.conf
[Autologin]
User=onthego
Session=plasma
EOF

echo "==> [3/6] Hiding Linux & Silencing Boot..."
# Completely hide terminal text on future boots
sed -i 's/options /options quiet loglevel=3 vt.global_cursor_default=0 /' /boot/loader/entries/*.conf 2>/dev/null || true

echo "==> [4/6] Setting Up Double-Click Windows .EXE Launcher..."
mkdir -p /usr/local/bin
cat << 'EOF' > /usr/local/bin/onthego-wine
#!/bin/bash
export WINEPREFIX="$HOME/.wine"
export WINEFSYNC=1
export WINEESYNC=1
if command -v gamemoderun &> /dev/null; then
    gamemoderun wine "$@"
else
    wine "$@"
fi
EOF
chmod +x /usr/local/bin/onthego-wine

mkdir -p /usr/share/applications
cat << 'EOF' > /usr/share/applications/onthego-wine.desktop
[Desktop Entry]
Type=Application
Name=Windows Program Loader
Exec=/usr/local/bin/onthego-wine %f
MimeType=application/x-ms-dos-executable;application/x-msi;
Icon=wine
Terminal=false
StartupNotify=true
EOF

echo "==> [5/6] Downloading macOS Sequoia Desktop Theme..."
pacman -Sy --noconfirm git wget
su - onthego -c "
    git clone --depth=1 https://github.com/vinceliuice/WhiteSur-kde.git /tmp/WhiteSur-kde
    cd /tmp/WhiteSur-kde && ./install.sh
    rm -rf /tmp/WhiteSur-kde
"

echo "==> [6/6] Starting Graphical macOS Desktop..."
systemctl enable sddm
systemctl restart sddm
