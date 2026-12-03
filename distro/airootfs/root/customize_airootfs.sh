#!/usr/bin/bash

set -e

ln -sf /usr/share/zoneinfo/UTC /etc/localtime
sed -i 's/^#en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
echo 'LANG=en_US.UTF-8' >/etc/locale.conf
locale-gen

if ! id live >/dev/null 2>&1; then
    useradd -m -G wheel,audio,video,power,storage,network -s /usr/bin/bash live
fi
passwd -d live

echo 'live' >/etc/hostname
systemctl enable NetworkManager.service sddm.service bluetooth.service
systemctl enable orion-welcome.service
systemctl enable earlyoom.service
systemctl enable systemd-oomd.service

mkdir -p /etc/skel/Desktop
cp /usr/share/applications/orion-setup.desktop /etc/skel/Desktop/ 2>/dev/null || true
cp /usr/share/applications/orion-setup.desktop /home/live/Desktop/ 2>/dev/null || true
cp /usr/share/applications/orion-hardware.desktop /etc/skel/Desktop/ 2>/dev/null || true
cp /usr/share/applications/orion-hardware.desktop /home/live/Desktop/ 2>/dev/null || true
cp /usr/share/applications/orion-gaming.desktop /etc/skel/Desktop/ 2>/dev/null || true
cp /usr/share/applications/orion-gaming.desktop /home/live/Desktop/ 2>/dev/null || true
cp /usr/share/applications/orion-memory.desktop /etc/skel/Desktop/ 2>/dev/null || true
cp /usr/share/applications/orion-memory.desktop /home/live/Desktop/ 2>/dev/null || true
cp /usr/share/applications/orion-recovery.desktop /etc/skel/Desktop/ 2>/dev/null || true
cp /usr/share/applications/orion-recovery.desktop /home/live/Desktop/ 2>/dev/null || true
cp /usr/share/applications/orion-game-compatibility.desktop /etc/skel/Desktop/ 2>/dev/null || true
cp /usr/share/applications/orion-game-compatibility.desktop /home/live/Desktop/ 2>/dev/null || true
chmod 755 /usr/share/applications/orion-setup.desktop
chmod 755 /usr/share/applications/orion-hardware.desktop
chmod 755 /usr/share/applications/orion-gaming.desktop
chmod 755 /usr/share/applications/orion-memory.desktop
chmod 755 /usr/local/bin/orion-hardware
chmod 755 /usr/local/bin/orion-gaming
chmod 755 /usr/local/bin/orion-oom-status
chmod 755 /usr/share/applications/orion-recovery.desktop
chmod 755 /usr/share/applications/orion-game-compatibility.desktop
chmod 755 /usr/local/bin/orion-recovery
chmod 755 /usr/local/bin/orion-game-compatibility

chmod 755 /usr/local/bin/orion-welcome
chmod 755 /usr/local/bin/orion-install
