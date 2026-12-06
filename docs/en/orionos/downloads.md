# Download and install OrionOS

OrionOS is experimental. Test the image in a virtual machine first and back up
important data.

## Download the ISO

Find current builds on the
[GitHub Releases page](https://github.com/ologuymmm89yy-arch/Orion/releases/latest).
Because GitHub Releases limits each asset to under 2 GiB, each image is
published in multiple parts. Download every `OrionOS-x86_64.iso.part-*` file
and the checksum, or run the script to download, join, and verify them:

```bash
curl -fL https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/download-orionos.sh -o download-orionos.sh
bash download-orionos.sh
```

On Windows, run the PowerShell script. By default it creates a folder under
`Downloads`; use `-OutputDirectory` to choose another path:

```powershell
Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/download-orionos.ps1 -OutFile download-orionos.ps1
.\download-orionos.ps1 -OpenRufus
```

It verifies the checksum and opens an installed Rufus or its official website.
Third-party applications are not stored in the Orion repository.

## Write a bootable USB drive

- **Windows:** use [official Rufus](https://rufus.ie/), select the verified ISO,
  and double-check the USB target. Writing erases the selected drive.
- **Linux:** use GNOME Disks if installed, or the built-in `dd` command:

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
the terminal. The installer leaves disk selection and partitioning interactive;
check the target carefully and back up important data first.

Use the shared terminal module interface to choose package blocks:

```bash
orion-modules list
sudo orion-modules apply gaming recovery developer
```

The full profile is selected by default: KDE desktop, gaming, graphics drivers,
storage/recovery, development, and shell tools. Enable the security block
separately. The installer adds only selected packages and setup actions to
Archinstall; it does not choose or erase a disk automatically. On an installed
system, the same command installs packages and runs each selected module's
setup actions.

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
Arch Live and having an internet connection. Archinstall will ask you to select
the disk and configure partitions manually. Do not run this without a backup of
any data you need to keep.

## Automated builds

GitHub Actions builds and publishes the ISO when a tag matching `orionos-v*` is
pushed. The workflow builds on Arch Linux, splits the image into files below
2 GiB, calculates a checksum, and attaches the files to a GitHub Release.
GitHub Actions also checks the documentation build; Render can publish the site
automatically when its connected branch is updated.
