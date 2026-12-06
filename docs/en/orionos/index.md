# OrionOS

OrionOS is an experimental Arch Linux-based system for desktop PCs and gaming.
The current profile includes KDE Plasma, Steam, Lutris, Wine/Proton, GameMode,
MangoHUD, and diagnostic and recovery tools.

This is a **beta release**, not a finished replacement for a stable operating
system. The new image, BIOS/UEFI installer, and USB-writing scripts have not
completed end-to-end testing. Start only in a virtual machine; do not install
it on your main computer. See the
[OrionOS beta release](https://github.com/ologuymmm89yy-arch/Orion/releases/tag/orionos-v2026.12.06.5-beta.1)
and [VM testing guide](/en/orionos/virtual-machine).

## What the image includes

- KDE Plasma desktop;
- Steam, Lutris, Wine/Proton, and Gamescope;
- graphics drivers and Vulkan packages for common GPUs;
- NetworkManager and PipeWire services;
- disk, SMART diagnostics, and recovery utilities;
- Orion tools for hardware checks, game compatibility, and recovery.

A Steam listing does not guarantee that a game runs on Linux. Check anti-cheat
and third-party launcher requirements.

<VideoPlaceholder title="First boot and OrionOS desktop tour" />

## Safety and installation

Verify the downloaded ISO against the checksum file from the same release.
Do not attach real disks with important data to a virtual machine. Before
testing on physical hardware, confirm that the ISO boots and that the hardware
is supported.

OrionOS does not bypass firmware passwords, Secure Boot, or device management.
If a VM blocks an unsigned bootloader, change Secure Boot only in that VM's
settings.

## Guides

- [Download and install OrionOS](/en/orionos/downloads)
- [Testing in a virtual machine](/en/orionos/virtual-machine)
- [Games and app installation](/en/orionos/games-and-apps)
- [Storage and recovery](/en/orionos/storage-and-recovery)
- [Building the image](https://github.com/ologuymmm89yy-arch/Orion/blob/main/distro/README.md)
