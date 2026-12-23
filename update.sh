#!/usr/bin/env bash
# ==============================================================================
# oN The Go - Complete Remote System Updater & GUI Transformer
# ==============================================================================
set -e

echo "==> [1/7] Cleaning Locks & Enabling 32-bit Multilib Repos..."
rm -f /var/lib/pacman/db.lck || true
if ! grep -q "\[multilib\]" /etc/pacman.conf; then
    echo -e "\n[multilib]\nInclude = /etc/pacman.d/mirrorlist" >> /etc/pacman.conf
fi

echo "==> [2/7] Installing Missing Display Engine & Intel Drivers..."
pacman-key --init || true
pacman-key --populate archlinux || true
pacman -Sy --noconfirm --needed \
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
    git \
    wget \
    curl \
    sudo

echo "==> [3/7] Setting Up 'onthego' User & Passwordless Auto-Login..."
if ! id -u onthego &>/dev/null; then
    useradd -m -g users -G wheel,audio,video,input,storage -s /bin/bash onthego
fi
passwd -d onthego
echo "onthego ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/onthego
chown -R onthego:users /home/onthego

mkdir -p /etc/sddm.conf.d
cat << 'EOF' > /etc/sddm.conf.d/autologin.conf
[Autologin]
User=onthego
Session=plasma
EOF

echo "==> [4/7] Hiding Linux & Silencing Future Boots..."
sed -i 's/options /options quiet loglevel=3 splash vt.global_cursor_default=0 /' /boot/loader/entries/*.conf 2>/dev/null || true

echo "==> [5/7] Configuring Native Windows .EXE Double-Click Runner..."
mkdir -p /usr/local/bin
cat << 'EOF' > /usr/local/bin/onthego-exe-run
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
EOF
chmod +x /usr/local/bin/onthego-exe-run

mkdir -p /usr/share/applications
cat << 'EOF' > /usr/share/applications/onthego-wine.desktop
[Desktop Entry]
Type=Application
Name=oN The Go Windows Runner
Exec=/usr/local/bin/onthego-exe-run %f
MimeType=application/x-ms-dos-executable;application/x-msi;
Icon=wine
Terminal=false
StartupNotify=true
Categories=System;Game;
EOF

echo "==> [6/7] Installing macOS Sequoia Desktop Theme..."
su - onthego -c "
    git clone --depth=1 https://github.com/vinceliuice/WhiteSur-kde.git /tmp/WhiteSur-kde
    cd /tmp/WhiteSur-kde && ./install.sh
    rm -rf /tmp/WhiteSur-kde
" || true

echo "==> [7/7] Launching Graphical Desktop..."
systemctl enable sddm
systemctl restart sddm

echo "==> UPDATE COMPLETE! Welcome to oN The Go."
