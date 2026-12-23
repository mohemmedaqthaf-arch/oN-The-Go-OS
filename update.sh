cat << 'EOF' > /root/fix.sh
#!/usr/bin/env bash
echo "=========================================================="
echo "      oN The Go - Master System Update & GUI Setup        "
echo "=========================================================="

# 1. Clean pacman locks & setup repositories
rm -f /var/lib/pacman/db.lck 2>/dev/null || true
sed -i '/\[multilib\]/,/Include/ s/^#//' /etc/pacman.conf 2>/dev/null || true

# 2. Update keys and database
pacman-key --init || true
pacman-key --populate archlinux || true
pacman -Sy --noconfirm archlinux-keyring || true

# 3. Download all Desktop, Intel Graphics, and Wine Gaming components
echo "[+] Downloading display engine, Intel drivers, and Wine..."
pacman -S --noconfirm --needed \
    xorg-server \
    xf86-video-intel \
    mesa \
    lib32-mesa \
    vulkan-intel \
    lib32-vulkan-intel \
    plasma-desktop \
    plasma-workspace \
    kwin \
    sddm \
    sddm-kcm \
    dolphin \
    konsole \
    wine \
    wine-mono \
    wine-gecko \
    winetricks \
    gamemode \
    lib32-gamemode \
    pipewire \
    pipewire-pulse \
    wireplumber \
    networkmanager \
    git \
    wget \
    curl \
    sudo

# 4. Create onthego user and set password to 1234
echo "[+] Configuring user onthego with password 1234..."
id -u onthego &>/dev/null || useradd -m -g users -G wheel,audio,video,input,storage,network -s /bin/bash onthego
echo "onthego:1234" | chpasswd
echo "root:1234" | chpasswd
echo "onthego ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/onthego
chown -R onthego:users /home/onthego
chmod 755 /home/onthego

# 5. Setup Windows-style Auto-Login to bypass password screen
echo "[+] Setting up Automatic Desktop Login..."
mkdir -p /etc/sddm.conf.d
cat << 'AUTOLOG' > /etc/sddm.conf.d/autologin.conf
[Autologin]
User=onthego
Session=plasma
AUTOLOG

# 6. Configure Windows .EXE Double-Click Runner
echo "[+] Creating .exe game execution engine..."
mkdir -p /usr/local/bin
cat << 'RUNNER' > /usr/local/bin/onthego-wine
#!/bin/bash
export WINEPREFIX="$HOME/.wine"
export WINEFSYNC=1
export WINEESYNC=1
export MESA_GL_THREAD=true
export __GL_THREADED_OPTIMIZATIONS=1
if command -v gamemoderun &> /dev/null; then
    gamemoderun wine "$@"
else
    wine "$@"
fi
RUNNER
chmod +x /usr/local/bin/onthego-wine

mkdir -p /usr/share/applications
cat << 'DESK' > /usr/share/applications/onthego-wine.desktop
[Desktop Entry]
Type=Application
Name=Windows Program Loader
Exec=/usr/local/bin/onthego-wine %f
MimeType=application/x-ms-dos-executable;application/x-msi;
Icon=wine
Terminal=false
StartupNotify=true
Categories=System;Game;
DESK

# 7. Apply low-latency gaming tweaks
mkdir -p /etc/sysctl.d
cat << 'SYS' > /etc/sysctl.d/99-gaming.conf
vm.max_map_count=2147483642
vm.swappiness=10
kernel.split_lock_mitigate=0
SYS
sysctl --system 2>/dev/null || true

# 8. Download & install macOS Sequoia Theme
echo "[+] Downloading macOS WhiteSur theme..."
su - onthego -c "
    git clone --depth=1 https://github.com/vinceliuice/WhiteSur-kde.git /tmp/WhiteSur-kde
    cd /tmp/WhiteSur-kde && ./install.sh
    rm -rf /tmp/WhiteSur-kde
" 2>/dev/null || true

# 9. Enable services and launch desktop
echo "[+] Starting Graphical Interface..."
systemctl enable NetworkManager 2>/dev/null || true
systemctl enable sddm 2>/dev/null || true
systemctl restart sddm

echo "=========================================================="
echo "          ALL DONE! WELCOME TO oN The Go OS              "
echo "=========================================================="
EOF
chmod +x /root/fix.sh
bash /root/fix.sh
