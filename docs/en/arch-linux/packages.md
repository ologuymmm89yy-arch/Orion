# Packages and updates

Arch is a rolling-release distribution: official packages are updated
continuously. Keep the system consistent by applying full system upgrades.

## Update the system

```bash
sudo pacman -Syu
```

Avoid running `pacman -Sy` by itself without upgrading the whole system.
Partial upgrades can leave incompatible package versions installed.

## Search for and install software

Search by package name:

```bash
pacman -Ss package-name
```

Install from the official repositories:

```bash
sudo pacman -S package-name
```

Remove a package and its unused dependencies:

```bash
sudo pacman -Rns package-name
```

Review the transaction summary before confirming. Do not remove large groups
of system components unless you understand the consequences.

## Package sources

Prefer signed official Arch repositories. The AUR contains user-maintained
PKGBUILDs: read the build instructions and check where they download source
files from before building. A package signature or a familiar website does
not guarantee that software is free of bugs or vulnerabilities.

## Further reading

- [Pacman](https://wiki.archlinux.org/title/Pacman)
- [System maintenance](https://wiki.archlinux.org/title/System_maintenance)
- [Arch User Repository](https://wiki.archlinux.org/title/Arch_User_Repository)

<VideoPlaceholder title="Searching, installing, and updating Arch packages" />
