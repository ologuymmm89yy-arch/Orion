# OrionOS

OrionOS is an Arch Linux-based live desktop and installer for PC gaming.

## Included

- KDE Plasma and SDDM
- Steam, Lutris, Wine, GameMode and MangoHUD
- AMD and Intel Vulkan/Mesa support
- NetworkManager, PipeWire and Bluetooth
- Arch installation through `archinstall`
- Automatic Systemd-boot and UEFI configuration
- Plasma system monitor and hardware/storage tools
- Steam, Lutris, gamescope, GameMode and MangoHUD
- Heroic Games Launcher for Epic Games Store, GOG and Amazon Games
- Orion Game Compatibility checker with Steam search, ProtonDB summaries and
  anti-cheat status data from Are We Anti-Cheat Yet?
- Valve Proton and Steam Linux Runtime support through Steam
- ProtonUp-Qt for optional community-compatible Proton builds
- DXVK, VKD3D, Wine Mono and Wine Gecko compatibility components
- ZRAM swap and a preconfigured GameMode profile
- EarlyOOM protection before RAM exhaustion, plus systemd-oomd cgroup pressure control
- Orion Recovery: native Linux alternatives to startup repair, disk check,
  system backup, bootloader repair and recovery terminal
- UEFI firmware settings and Memtest86+ are available from the ISO boot menu
- Selected disk/file recovery tools (TestDisk/PhotoRec, GNU ddrescue, Foremost)
- Firmware device/update inspection through fwupd
- Microsoft PowerShell 7 (`pwsh`), installed from the official release archive
  with SHA-256 verification during guided installation
- KDE Discover for graphical app installation and updates

## Build requirements

Build on Arch Linux:

```bash
sudo pacman -Syu archiso
sudo ./distro/build.sh
```

The ISO will be written to `distro/out/`. The build script layers the OrionOS
settings over Archiso's current `releng` profile so BIOS and UEFI boot files
are included.

## Boot troubleshooting

The earlier `v0.1.0-orionos-vbox` preview included a NetworkManager service
override with an invalid startup command. This has been removed from the
profile; build a new ISO from the updated branch to get the fix. On the older
image, NetworkManager may fail to start, with DNS and time-sync failures as
possible follow-on errors. A wait for a `/dev/disk/by-uuid/...` device is a
separate storage/device timeout and needs its exact UUID and surrounding log
lines to diagnose.

## Write to USB

Replace `/dev/sdX` with the USB device:

```bash
sudo dd if=distro/out/OrionOS-*.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

Do not use the disk containing the current OS.

## Secure Boot

The first boot should work in most UEFI systems. If Secure Boot blocks the image:

1. Select the USB in the UEFI boot menu.
2. Temporarily disable Secure Boot only when the owner of the PC is allowed to do so.
3. Enable Secure Boot again after producing a signed OrionOS build.

For school-managed devices, firmware passwords and management locks must be removed by the device owner or administrator.

## Installation behavior

`orion-install` automatically supplies OrionOS package, desktop, network,
graphics, audio and Systemd-boot settings. It deliberately leaves disk
selection and partition wiping interactive: disk layouts cannot be chosen
automatically without risking data loss.

After installation, use:

- **System Monitor** for processes, CPU, memory and network usage;
- **Partition Manager** for mounted disks and storage partitions;
- **Orion Hardware** for CPU, GPU, USB and storage information.
- **Orion Recovery** for repair actions. The UEFI setup action requests a
  firmware reboot; it cannot bypass a firmware password or management lock.
- **Unmount installed system** in Orion Recovery before running filesystem
  checks or leaving the recovery session.

OrionOS uses selected recovery utilities available in Arch repositories rather
than enabling the full BlackArch repository. BlackArch is a security-testing
distribution; installing its whole repository would add unrelated tools and
increase maintenance and security risk. File carving and disk recovery can
take a long time; always write recovered files to a separate drive.

## Game launchers

Steam and Heroic are installed side by side. Heroic is an open-source client
for Epic Games Store, GOG and Amazon Games; sign in with the relevant account
inside Heroic. Game compatibility varies, especially for titles that require
unsupported anti-cheat or Windows-only services.

Orion Game Compatibility can search by title or Steam App ID, show the current
ProtonDB tier/report count and the upstream anti-cheat entry when one exists,
then open the Steam or ProtonDB page or launch the game through Steam. Missing
anti-cheat data is shown as unknown, not as evidence that a game works. The
checker requires an internet connection and does not bypass anti-cheat.
Sources: [ProtonDB](https://www.protondb.com/) and [Are We Anti-Cheat Yet?](https://areweanticheatyet.com/).

## PowerShell

The guided installer downloads the pinned PowerShell 7.7.0 Linux x64 release
from the official PowerShell GitHub project, verifies its SHA-256 checksum, and
installs `pwsh` under `/opt/microsoft/powershell/7`. Open Konsole and run
`pwsh` to start it. The Orion profile includes familiar `ipconfig` and
`systeminfo` aliases plus `Get-OrionNetwork`, `Get-OrionStorage`,
`Get-OrionHardware`, and `Update-OrionOS`. The version and checksum should be
updated together when OrionOS moves to a newer upstream release.

## Familiar desktop

OrionOS uses KDE Plasma, which already provides a bottom taskbar, an application
launcher, Dolphin file manager, and graphical system settings. KDE Discover
provides a graphical app/update center; System Monitor and Orion Hardware cover
common task/device inspection tasks. These are familiar workflows, while
OrionOS keeps Linux package management and system behavior rather than
pretending to be Windows.
