[Project Status: Maintenance Paused
Active development and support for OrionOS are currently paused indefinitely.
​Important Notice:
​OrionOS is in beta and is intended for virtual machine (VM) testing only — do not install it on a primary computer or a disk containing data you need to keep.
​Known issue with the initial release: The first preview/release build failed to boot properly. Use the newer orionos-v2026.12.06.5-beta.1 release (or build a fresh ISO from the latest profile) for VM testing.]
# OrionOS

OrionOS is an experimental Arch Linux-based live desktop and installer for PC
gaming. It uses KDE Plasma and includes Steam, Lutris, Heroic, Wine/Proton,
Gamescope, GameMode, MangoHUD, hardware diagnostics, and recovery utilities.

**The current release, `orionos-v2026.12.06.5-beta.1`, is an untested beta.**
The ISO, BIOS/UEFI installer, and USB-writing launchers have not completed
end-to-end testing. Test only in a virtual machine first; do not install it on
a primary computer or a disk containing data you need to keep. See the
[beta release](https://github.com/ologuymmm89yy-arch/Orion/releases/tag/orionos-v2026.12.06.5-beta.1).

## Included

- KDE Plasma, SDDM, NetworkManager, PipeWire, and Bluetooth;
- Steam, Lutris, Heroic, Wine/Proton, Gamescope, GameMode, and MangoHUD;
- Vulkan/Mesa packages and NVIDIA, AMD, and Intel graphics support;
- Orion Game Compatibility checker with ProtonDB and anti-cheat information;
- ZRAM, EarlyOOM, and systemd-oomd memory pressure handling;
- hardware, storage, SMART, and firmware inspection tools;
- filesystem, snapshot, boot, and file-recovery utilities;
- Zsh with autosuggestions, syntax highlighting, FZF, and Starship;
- graphical Flatpak permission management with Flatseal;
- GSmartControl for drive-health checks;
- PowerShell 7 for guided OrionOS installations.

Game compatibility depends on each game's graphics requirements, launcher,
and anti-cheat support. OrionOS does not bypass anti-cheat or device-management
restrictions.

## Build requirements

Build on Arch Linux with `archiso` installed:

```bash
sudo pacman -Syu archiso
sudo ./distro/build.sh
```

The ISO is written to `distro/out/`. The build script layers the OrionOS
profile over Archiso's `releng` profile, which provides BIOS and UEFI boot
files.

The profile uses level-3 Zstandard compression for initramfs and SquashFS to
reduce memory use and build time. A tmpfiles rule provides `/dev/fd` and
`/dev/std*` links needed by the initramfs hook inside the package-install
chroot.

### Optional security profile

The default ISO does not include ClamAV or YARA. To build an image with the
optional security tools:

```bash
sudo env ORION_SECURITY_PROFILE=core ./distro/build.sh
```

This enables ClamAV signature updates at low CPU and disk I/O priority, and
provides on-demand scanning through Orion File Scan. YARA is installed without
third-party rules. No real-time file scanner is enabled. Suricata, Falco, and
Wazuh are not integrated yet; they need additional network, kernel-driver, or
manager configuration. See
[the optional security profile](optional/security-core/README.md).

## App isolation and administrator access

For system components, prefer signed packages from the official Arch
repositories. For third-party desktop applications, prefer Flatpak from
Flathub and review permissions with Flatseal. Flatpak sandbox permissions
vary by application; do not assume every app has minimal access.

Downloading an AppImage, script, or binary from a developer website does not
isolate or automatically make it trustworthy. Verify publishers and
signatures/checksums. Steam/Proton games are not automatically placed in an
extra sandbox to preserve compatibility.

Zsh is the default shell for the live user and is configured for users created
during OrionOS installation. Use `please command` as an alias for
`sudo command`, or `admin` to open an administrator shell. Passwordless sudo
is limited to the disposable live session; installed systems use normal
administrator authentication.

Linux system files retain normal root ownership and permissions. OrionOS does
not make the system tree writable to regular users.

## Boot troubleshooting

An earlier preview included an invalid NetworkManager service override. It was
removed from the profile; build a new ISO to get the fix. On the old image,
NetworkManager may fail to start, followed by DNS or time-sync errors.

A wait for a `/dev/disk/by-uuid/...` device is a separate storage timeout.
Diagnose it using the exact UUID and surrounding boot log lines.

If Hyper-V or VirtualBox blocks an unsigned bootloader with Secure Boot, that
message appears before Linux starts and does not by itself indicate a damaged
ISO. For testing, change Secure Boot only in that virtual machine's settings.
Do not bypass firmware passwords or school/device management restrictions.

## Write the ISO to USB

The download kit has platform-specific launchers in `distro/usb-kit/`. On
Linux, run:

```bash
bash distro/usb-kit/Linux/start.sh
```

On Windows, right-click `distro/usb-kit/Windows/start.bat` and select **Run as
administrator**. The launchers download the latest ISO parts, assemble the
image, verify its SHA-256 checksum, list eligible USB disks, and ask for an
exact confirmation before writing. The selected USB is erased. Pressing
Ctrl+C during writing stops the process but leaves the USB incomplete. The
verified ISO and download parts are kept in `Downloads/OrionOS-USB-Kit/`.

Alternatively, use [Rufus](https://rufus.ie/) on Windows or GNOME Disks on
Linux. Do not store Rufus or other third-party USB-writing binaries in this
repository; download them from their official sites.

## Installation

`orion-install` opens Orion Setup, which detects BIOS or UEFI, selects GRUB or
systemd-boot accordingly, and prepares a default EXT4 layout for one selected
whole disk. The installer lists only writable, unmounted disks and asks for
confirmation before Archinstall can erase the selected disk. This erases all
existing partitions and data on that disk; back up important files first.
BIOS mode uses MBR and is limited to disks up to 2 TiB; boot in UEFI mode for
larger disks.

### Modular terminal profile

`orion-modules` provides one terminal interface for OrionOS package blocks.
The full profile is selected by default; the optional security-tools block is
off unless selected:

```bash
orion-modules list
sudo orion-modules apply gaming recovery developer
```

The same choices are offered interactively before Orion Setup starts.
Available blocks include KDE desktop,
PC gaming, graphics drivers, storage and recovery, optional security tools,
and developer tools. The command adds selected packages and setup actions to
the Archinstall configuration, or installs them on an existing OrionOS system.
It does not automatically erase disks or replace disk choices. The security
block installs ClamAV and YARA command-line tools only; use the optional
`ORION_SECURITY_PROFILE=core` build for Orion File Scan and its configured
signature updater. Packages come from official Arch repositories (including
multilib), desktop apps from Flathub, and PowerShell from its official GitHub
release with a pinned SHA-256. AUR packages are not built or installed
automatically.

After installation:

- use **System Monitor** to inspect processes, CPU, memory, and network;
- use **Partition Manager** to inspect mounted disks and partitions;
- use **Orion Hardware** for CPU, GPU, USB, and storage information;
- use **Orion Recovery** for repair actions.

Unmount an installed system in Orion Recovery before filesystem checks. Save
recovered files to a separate drive. Disk recovery and file carving can take a
long time.

### Online installation without the OrionOS ISO

Boot from the official [Arch Linux installation image](https://archlinux.org/download/)
and run the network installer:

```bash
curl -fL https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/install-online.sh -o install-online.sh
bash install-online.sh
```

It downloads and runs the same Orion Setup used by the ISO. BIOS and UEFI are
supported; Orion Setup selects GRUB for BIOS and systemd-boot for UEFI. After
you choose a whole disk and confirm erasure, it prepares the default EXT4
layout. The installer does not run from Windows or bypass firmware or
device-management restrictions. BIOS mode uses MBR and is limited to disks up
to 2 TiB; boot in UEFI mode for larger disks.

OrionOS uses selected recovery utilities from Arch repositories rather than
enabling the full BlackArch repository. BlackArch is a security-testing
distribution; installing its entire repository would add unrelated tools and
increase maintenance and security risk.

## Game launchers

Steam and Heroic are installed side by side. Heroic is an open-source client
for Epic Games Store, GOG, and Amazon Games. Sign in to the relevant account
inside Heroic.

Orion Game Compatibility can search by game title or Steam App ID, show
ProtonDB reports and upstream anti-cheat information, and open the relevant
pages. Missing anti-cheat data is shown as unknown, not as evidence that a
game works. The checker requires an internet connection and does not bypass
anti-cheat.

Sources: [ProtonDB](https://www.protondb.com/) and
[Are We Anti-Cheat Yet?](https://areweanticheatyet.com/).

## PowerShell

The guided installer downloads the pinned PowerShell 7.7.0 Linux x64 release
from the official PowerShell GitHub project, verifies its SHA-256 checksum,
and installs `pwsh` under `/opt/microsoft/powershell/7`. Open Konsole and run
`pwsh` to start it.

The Orion profile includes familiar `ipconfig` and `systeminfo` aliases plus
`Get-OrionNetwork`, `Get-OrionStorage`, `Get-OrionHardware`, and
`Update-OrionOS`. Update the pinned version and checksum together when
OrionOS moves to a newer upstream release.

## Familiar desktop

KDE Plasma provides a bottom taskbar, application launcher, Dolphin file
manager, and graphical system settings. KDE Discover provides a graphical
application and update center; System Monitor and Orion Hardware cover common
system-inspection tasks.

## Releases and automated builds

ISO files are published as GitHub Release assets, not committed to the Git
repository. GitHub Releases limits each asset to under 2 GiB, so the release
workflow splits the ISO into numbered parts and publishes a SHA-256 checksum.
The Bash and PowerShell download scripts reassemble the parts and verify the
checksum before offering USB writing. Platform launchers are in
`distro/usb-kit/Linux/` and `distro/usb-kit/Windows/`. Push a tag matching
`orionos-v*` to build and publish a release.
Documentation is built in GitHub Actions, while a connected Render site can
deploy when its branch is updated.
