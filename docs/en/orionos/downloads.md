# Download and install OrionOS

OrionOS is experimental. `orionos-v2026.12.06.5-beta.1` is a beta release:
the ISO, BIOS/UEFI installer, and USB-writing scripts have not completed
end-to-end testing. Do not install it on your main computer.
[Open the beta release](https://github.com/ologuymmm89yy-arch/Orion/releases/tag/orionos-v2026.12.06.5-beta.1).

## Download the ISO

Find current builds on the
[OrionOS beta release](https://github.com/ologuymmm89yy-arch/Orion/releases/tag/orionos-v2026.12.06.5-beta.1).
Because GitHub Releases limits each asset to under 2 GiB, each image is
published in multiple parts. Download every `OrionOS-x86_64.iso.part-*` file
and the checksum, or use the platform launcher below to download, join, and
verify them.

To automatically download the image and write a USB drive on Linux, run:

```bash
bash distro/usb-kit/Linux/start.sh
```

On Windows, right-click `distro/usb-kit/Windows/start.bat` and choose **Run as
administrator**. The scripts download the ISO parts, assemble the image,
verify its SHA-256 checksum, and list eligible USB disks. You must enter an
exact confirmation before writing. The selected USB disk will be erased.
Ctrl+C stops the write but leaves the USB incomplete.

The ISO, parts, checksum, and matching launcher are saved under
`Downloads/OrionOS-USB-Kit/`. You can also write the ISO manually with GNOME
Disks on Linux or [official Rufus](https://rufus.ie/) on Windows. Third-party
applications are not stored in the Orion repository.

## Write a bootable USB drive

- **Linux and Windows:** use the launchers in `distro/usb-kit/`. They verify
  the ISO, list eligible USB disks, and require confirmation before writing.
- **Manual option:** use GNOME Disks on Linux or
  [official Rufus](https://rufus.ie/) on Windows.

To write manually on Linux, use the built-in `dd` command:

```bash
lsblk -p -o NAME,TYPE,SIZE,MODEL,MOUNTPOINTS
sudo dd if=OrionOS-x86_64.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

Replace `/dev/sdX` with the whole USB device, not a partition such as
`/dev/sdX1`. This command erases the selected device. Verify its name and
disconnect drives that must not be erased. Download
[GNOME Disks](https://apps.gnome.org/DiskUtility/) and
[Rufus](https://rufus.ie/) only from their official sites.

## Install from the OrionOS ISO

Boot from the USB drive and open **Orion Install**, or run `orion-install` in
the terminal. Orion Setup supports BIOS and UEFI, selecting GRUB for BIOS and
systemd-boot for UEFI. Choose a whole disk and confirm erasure to create the
default EXT4 layout. All partitions and data on the selected disk will be
erased; back up important files first.
BIOS mode uses MBR and is limited to disks up to 2 TiB; boot in UEFI mode for
larger disks.

Use the shared terminal module interface to choose package blocks:

```bash
orion-modules list
sudo orion-modules apply gaming recovery developer
```

The full profile is selected by default: KDE desktop, gaming, graphics drivers,
storage/recovery, development, and shell tools. Enable the security block
separately. The installer adds only selected packages and setup actions to
Archinstall. On an installed system, the same command installs packages and
runs each selected module's setup actions.

The security block adds ClamAV and YARA command-line tools only. To get Orion
File Scan and the configured signature updater, build with
`ORION_SECURITY_PROFILE=core`.
Packages come from official Arch Linux repositories, desktop apps from Flathub,
and PowerShell from its official GitHub release with a pinned SHA-256. AUR
packages are not built automatically.

## Install without the OrionOS ISO

Boot from the official [Arch Linux installation image](https://archlinux.org/download/)
and run the OrionOS network profile from Arch Live:

```bash
curl -fL https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/install-online.sh -o install-online.sh
bash install-online.sh
```

This avoids downloading the large OrionOS ISO, but still requires booting into
Arch Live and having an internet connection. It runs the same Orion Setup as the
ISO, supporting both BIOS and UEFI. The selected disk is partitioned only after
you choose it and confirm erasure. All data on that disk will be erased, so
back up anything you need to keep. BIOS mode uses MBR and is limited to disks
up to 2 TiB; boot in UEFI mode for larger disks.

## Automated builds

GitHub Actions builds and publishes the ISO when a tag matching `orionos-v*` is
pushed. The workflow builds on Arch Linux, splits the image into files below
2 GiB, calculates a checksum, and attaches the files to a GitHub Release.
GitHub Actions also checks the documentation build; Render can publish the site
automatically when its connected branch is updated.
