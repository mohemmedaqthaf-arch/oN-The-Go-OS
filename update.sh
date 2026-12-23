cat << 'EOF' > /root/master-setup.sh
#!/usr/bin/env bash
# ==============================================================================
# oN The Go - Complete OS Transformation Script
# ==============================================================================
set -e

echo "===================================================================="
echo "          oN The Go: Beginning Master System Transformation         "
echo "===================================================================="

# ------------------------------------------------------------------------------
# STEP 1: Filesystem, Locks, and Repository Initialization
# ------------------------------------------------------------------------------
echo "[1/8] Preparing repositories and clearing system locks..."
rm -f /var/lib/pacman/db.lck 2>/dev/null || true

# Enable 32-bit Multilib for Windows gaming binaries
if ! grep -q "\[multilib\]" /etc/pacman.conf; then
    cat << 'REPOS' >> /etc/pacman.conf

[multilib]
Include = /etc/pacman.d/mirrorlist
REPOS
fi

# Refresh pacman keyring
pacman-key --init
pacman-key --populate archlinux
pacman -Sy --noconfirm archlinux-keyring

# ------------------------------------------------------------------------------
# STEP 2: Purge Crashing Drivers & Install Modern Intel Display Stack
# ------------------------------------------------------------------------------
echo "[2/8] Fixing Intel Display Engine (Eliminating Black Screen)..."
# Remove the legacy driver that crashes modern Intel UHD/Iris Xe/Arc chips
pacman -Rdd --noconfirm xf86-video-intel 2>/dev/null || true

# Install modern Wayland display architecture + full Intel Vulkan/Mesa drivers
pacman -S --noconfirm --needed --overwrite '*' \
    xorg-server \
    xorg-xwayland \
    mesa \
    lib32-mesa \
    vulkan-intel \
    lib32-vulkan-intel \
    vulkan-icd-loader \
    lib32-vulkan-icd-loader \
    intel-media-driver \
    plasma-desktop \
    plasma-workspace \
    plasma-wayland-session \
    qt5-wayland \
    qt6-wayland \
    kwin \
    sddm \
    sddm-kcm \
    dolphin \
    konsole \
    ark \
    polkit-kde-agent \
    power-profiles-daemon

# ------------------------------------------------------------------------------
# STEP 3: Install Gaming Stack & Windows .EXE Engine
# ------------------------------------------------------------------------------
echo "[3/8] Installing Windows .EXE Compatibility Engine & Audio Stack..."
pacman -S --noconfirm --needed --overwrite '*' \
    wine \
    wine-mono \
    wine-gecko \
    winetricks \
    gamemode \
    lib32-gamemode \
    mangohud \
    lib32-mangohud \
    pipewire \
    pipewire-pulse \
    pipewire-alsa \
    pipewire-jack \
    wireplumber \
    networkmanager \
    network-manager-applet \
    bluez \
    bluez-utils \
    git \
    wget \
    curl \
    sudo \
    fastfetch

# ------------------------------------------------------------------------------
# STEP 4: Configure Native Windows .EXE Double-Click Runner
# ------------------------------------------------------------------------------
echo "[4/8] Building .EXE double-click execution bridge..."
mkdir -p /usr/local/bin
cat << 'RUNNER' > /usr/local/bin/onthego-wine-engine
#!/usr/bin/env bash
export WINEPREFIX="$HOME/.local/share/onthego/wine"
export WINEFSYNC=1
export WINEESYNC=1
export MESA_GL_THREAD=true
export __GL_THREADED_OPTIMIZATIONS=1
export DXVK_ENABLE_NVAPI=0

# Auto-initialize Wineprefix on first run
if [ ! -d "$WINEPREFIX" ]; then
    mkdir -p "$WINEPREFIX"
    wineboot -u &>/dev/null
fi

if command -v gamemoderun &> /dev/null; then
    gamemoderun wine "$@"
else
    wine "$@"
fi
RUNNER
chmod +x /usr/local/bin/onthego-wine-engine

# Associate .exe and .msi files across the entire OS
mkdir -p /usr/share/applications
cat << 'MIME' > /usr/share/applications/onthego-wine.desktop
[Desktop Entry]
Type=Application
Name=Windows Program Loader
Exec=/usr/local/bin/onthego-wine-engine %f
MimeType=application/x-ms-dos-executable;application/x-msi;application/x-ms-shortcut;
Icon=wine
Terminal=false
StartupNotify=true
Categories=System;Emulator;Game;
MIME

# Update system MIME database
update-desktop-database /usr/share/applications 2>/dev/null || true

# ------------------------------------------------------------------------------
# STEP 5: Low-Latency Intel CPU & Gaming Memory Optimizations
# ------------------------------------------------------------------------------
echo "[5/8] Applying Low-Latency Gaming Kernel Parameters..."
mkdir -p /etc/sysctl.d
cat << 'SYSCTL' > /etc/sysctl.d/99-onthego-gaming.conf
vm.max_map_count=2147483642
vm.swappiness=10
kernel.split_lock_mitigate=0
net.core.netdev_max_backlog=16384
net.core.somaxconn=8192
net.ipv4.tcp_fastopen=3
SYSCTL
sysctl --system 2>/dev/null || true

# ------------------------------------------------------------------------------
# STEP 6: User Configuration & Auto-Login Setup (Password: 1234)
# ------------------------------------------------------------------------------
echo "[6/8] Configuring user 'onthego' with password '1234' and Auto-Login..."
if ! id -u onthego &>/dev/null; then
    useradd -m -g users -G wheel,audio,video,input,storage,network -s /bin/bash onthego
fi

# Set passwords
echo "onthego:1234" | chpasswd
echo "root:1234" | chpasswd

# Grant sudo rights without password prompts
echo "onthego ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/onthego
chmod 440 /etc/sudoers.d/onthego
chown -R onthego:users /home/onthego
chmod 755 /home/onthego

# Configure SDDM display manager to use Wayland and automatically log in
mkdir -p /etc/sddm.conf.d
cat << 'SDDM' > /etc/sddm.conf.d/autologin.conf
[Theme]
Current=breeze

[Autologin]
User=onthego
Session=plasmawayland
Relogin=false

[General]
DisplayServer=wayland
SDDM

# ------------------------------------------------------------------------------
# STEP 7: macOS Sequoia Global UI Suite Installation
# ------------------------------------------------------------------------------
echo "[7/8] Deploying macOS Sequoia Interface, Fonts, and Layout..."
su - onthego -c "
    mkdir -p ~/.config
    # Clone and install the WhiteSur theme
    git clone --depth=1 https://github.com/vinceliuice/WhiteSur-kde.git /tmp/WhiteSur-kde
    cd /tmp/WhiteSur-kde
    ./install.sh
    rm -rf /tmp/WhiteSur-kde

    # Install WhiteSur Icon Theme
    git clone --depth=1 https://github.com/vinceliuice/WhiteSur-icon-theme.git /tmp/WhiteSur-icons
    cd /tmp/WhiteSur-icons
    ./install.sh -a
    rm -rf /tmp/WhiteSur-icons

    # Set Apple San Francisco Typography
    git clone --depth=1 https://github.com/vinceliuice/Apple-Fonts.git /tmp/Apple-Fonts
    mkdir -p ~/.local/share/fonts
    cp -r /tmp/Apple-Fonts/SF* ~/.local/share/fonts/
    fc-cache -f
    rm -rf /tmp/Apple-Fonts
" 2>/dev/null || true

# ------------------------------------------------------------------------------
# STEP 8: Silence Boot Output & Start the Graphical Engine
# ------------------------------------------------------------------------------
echo "[8/8] Silencing console logs and launching graphical session..."
# Suppress boot text messages on future boots
sed -i 's/options /options quiet loglevel=3 splash vt.global_cursor_default=0 /' /boot/loader/entries/*.conf 2>/dev/null || true

# Enable core system services
systemctl enable NetworkManager 2>/dev/null || true
systemctl enable sddm 2>/dev/null || true

echo "===================================================================="
echo "          TRANSFORMATION COMPLETE! Launching oN The Go...           "
echo "===================================================================="

# Restart display manager immediately
systemctl restart sddm
EOF

chmod +x /root/master-setup.sh
/root/master-setup.sh
