# OrionOS

OrionOS is an experimental Arch Linux live desktop and installer for PC
gaming. It includes KDE Plasma, Steam, Lutris, Heroic, Proton compatibility
tools, hardware diagnostics, and recovery utilities.

## Download

The VirtualBox preview is published as a split ISO release:

<https://github.com/ologuymmm89yy-arch/Orion/releases/tag/v0.1.0-orionos-vbox>

See [docs/ORIONOS.md](docs/ORIONOS.md) for download reconstruction, checksums,
and VirtualBox settings.

## Build

Build on Arch Linux with `archiso` installed:

```bash
sudo pacman -Syu archiso
sudo ./distro/build.sh
```

See [distro/README.md](distro/README.md) for installation behavior, hardware
requirements, and recovery details.

## Safety and scope

Test the image in a virtual machine before using it on a physical computer.
Installation intentionally leaves disk selection and partition changes
interactive. OrionOS does not bypass firmware passwords or school/device
management locks.
