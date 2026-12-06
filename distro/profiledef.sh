#!/usr/bin/env bash

iso_name="OrionOS"
iso_label="ORION_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="OrionOS Project"
iso_application="OrionOS Arch-based PC gaming and desktop system"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="orion"
buildmodes=('iso')
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '3' '-b' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/default/earlyoom"]="0:0:644"
  ["/etc/gamemode.ini"]="0:0:644"
  ["/etc/hostname"]="0:0:644"
  ["/etc/mkinitcpio.conf.d/orion.conf"]="0:0:644"
  ["/etc/motd"]="0:0:644"
  ["/etc/os-release"]="0:0:644"
  ["/etc/sddm.conf.d/orion.conf"]="0:0:644"
  ["/etc/sudoers.d/99-orion-live"]="0:0:440"
  ["/etc/skel/.zshrc"]="0:0:644"
  ["/etc/systemd/oomd.conf.d/10-orion.conf"]="0:0:644"
  ["/etc/systemd/system/earlyoom.service.d/orion.conf"]="0:0:644"
  ["/etc/systemd/system/getty@tty1.service.d/autologin.conf"]="0:0:644"
  ["/etc/systemd/system/orion-welcome.service"]="0:0:644"
  ["/etc/systemd/system/user@.service.d/oom.conf"]="0:0:644"
  ["/etc/tmpfiles.d/orion-dev-stdio.conf"]="0:0:644"
  ["/etc/xdg/autostart/orion-welcome.desktop"]="0:0:644"
  ["/etc/zram-generator.conf"]="0:0:644"
  ["/root"]="0:0:750"
  ["/root/customize_airootfs.sh"]="0:0:755"
  ["/usr/share/applications/orion-game-compatibility.desktop"]="0:0:644"
  ["/usr/share/applications/orion-gaming.desktop"]="0:0:644"
  ["/usr/share/applications/orion-hardware.desktop"]="0:0:644"
  ["/usr/share/applications/orion-memory.desktop"]="0:0:644"
  ["/usr/share/applications/orion-recovery.desktop"]="0:0:644"
  ["/usr/share/applications/orion-setup.desktop"]="0:0:644"
  ["/usr/share/orion/archinstall/user_configuration.json"]="0:0:644"
  ["/usr/share/orion/modules.json"]="0:0:644"
  ["/usr/local/bin/orion-game-compatibility"]="0:0:755"
  ["/usr/local/bin/orion-gaming"]="0:0:755"
  ["/usr/local/bin/orion-hardware"]="0:0:755"
  ["/usr/local/bin/orion-install"]="0:0:755"
  ["/usr/local/bin/orion-modules"]="0:0:755"
  ["/usr/local/bin/orion-oom-status"]="0:0:755"
  ["/usr/local/bin/orion-recovery"]="0:0:755"
  ["/usr/local/bin/orion-welcome"]="0:0:755"
)

if [[ ${ORION_SECURITY_PROFILE:-none} == core ]]; then
  file_permissions["/etc/systemd/system/clamav-freshclam.service.d/orion-resources.conf"]="0:0:644"
  file_permissions["/usr/local/bin/orion-scan"]="0:0:755"
  file_permissions["/usr/share/applications/orion-scan.desktop"]="0:0:644"
fi
