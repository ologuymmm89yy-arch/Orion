# Arch Linux: getting started

Arch Linux is a flexible GNU/Linux distribution with a rolling release model.
You choose and configure much of the system yourself. This gives you control,
but also means updates and maintenance require care.

## Terminal and administrator access

Use a terminal to run commands. Prefix system changes with `sudo`:

```bash
sudo command
```

Do not run commands from videos or forums with `sudo` without understanding
which files and settings they change.

## Packages

Arch uses `pacman` to install and update official packages. Update the whole
system; do not perform partial upgrades:

```bash
sudo pacman -Syu
```

More examples are in [Packages and updates](/en/arch-linux/packages).

## Documentation and help

- [ArchWiki](https://wiki.archlinux.org/) is the main Arch Linux reference.
- [Official Arch Linux website](https://archlinux.org/).
- [Installation guide](https://wiki.archlinux.org/title/Installation_guide):
  use the current guide, as installation steps can change over time.

<VideoPlaceholder
  title="How to Install Arch Linux: Step-by-Step Guide (archinstall)"
  video-id="LiG2wMkcrFE"
/>

## Before installing

Back up important data. Installation and disk partitioning can permanently
erase files. If you are new to Linux, start with a virtual machine or a live
image.
