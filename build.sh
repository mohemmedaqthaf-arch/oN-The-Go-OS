#!/usr/bin/env bash
set -e

echo "=== [1/6] Initializing Pacman & Keys ==="
pacman-key --init
pacman-key --populate archlinux
pacman -Sy --noconfirm archlinux-keyring
pacman -Syu --noconfirm archiso git wget sudo curl

echo "=== [2/6] Preparing Profile Base ==="
mkdir -p /build
cp -r /usr/share/archiso/configs/releng /build/onthego
cd /build/onthego

# Enable 32-bit Multilib repository for Windows gaming
cat << 'EOF' >> pacman.conf

[multilib]
Include = /etc/pacman.d/mirrorlist
EOF

echo "=== [3/6] Adding All OS Packages ==="
cat << 'EOF' >> packages.x86_64
# Base Hardware & Intel Gaming Stack
linux
linux-headers
intel-ucode
mesa
lib32-mesa
vulkan-intel
lib32-vulkan-intel
vulkan-icd-loader
lib32-vulkan-icd-loader
xf86-video-intel

# Audio & Performance
pipewire
pipewire-pulse
pipewire-alsa
wireplumber
gamemode
lib32-gamemode
mangohud
lib32-mangohud

# macOS Desktop Environment
plasma-meta
plasma-wayland-session
kde-applications-meta
sddm
sddm-kcm
kvantum
networkmanager
network-manager-applet
bluez
bluez-utils

# Windows .EXE Compatibility Engine
wine
winetricks
wine-gecko
wine-mono
dosbox

# System Utilities & Installer
calamares
git
wget
curl
nano
sudo
which
EOF

echo "=== [4/6] Branding System as 'oN The Go' ==="
mkdir -p airootfs/etc
cat << 'EOF' > airootfs/etc/os-release
NAME="oN The Go"
PRETTY_NAME="oN The Go Gaming OS"
ID=onthego
ID_LIKE=arch
ANSI_COLOR="0;36"
HOME_URL="https://github.com"
EOF

cat << 'EOF' > airootfs/etc/hostname
onthego-pc
EOF

# Set up double-click .exe launcher
mkdir -p airootfs/usr/local/bin
cat << 'EOF' > airootfs/usr/local/bin/onthego-exe-launcher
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
chmod +x airootfs/usr/local/bin/onthego-exe-launcher

# Register Windows file associations
mkdir -p airootfs/usr/share/applications
cat << 'EOF' > airootfs/usr/share/applications/onthego-exe.desktop
[Desktop Entry]
Type=Application
Name=oN The Go Windows Runner
Exec=/usr/local/bin/onthego-exe-launcher %f
MimeType=application/x-ms-dos-executable;application/x-msi;
Icon=wine
Terminal=false
StartupNotify=true
EOF

# Enable Services
mkdir -p airootfs/etc/systemd/system/multi-user.target.wants
mkdir -p airootfs/etc/systemd/system/display-manager.service.wants
ln -sf /usr/lib/systemd/system/NetworkManager.service airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service
ln -sf /usr/lib/systemd/system/sddm.service airootfs/etc/systemd/system/display-manager.service

echo "=== [5/6] Applying Kernel Gaming Tweaks ==="
mkdir -p airootfs/etc/sysctl.d
cat << 'EOF' > airootfs/etc/sysctl.d/99-onthego.conf
vm.max_map_count=2147483642
vm.swappiness=10
kernel.split_lock_mitigate=0
EOF

echo "=== [6/6] Building Bootable ISO ==="
mkarchiso -v -w /tmp/archiso-tmp -o /out /build/onthego
chmod -R 777 /out
