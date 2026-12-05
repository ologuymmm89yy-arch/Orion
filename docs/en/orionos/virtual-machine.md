# Testing OrionOS in a virtual machine

A virtual machine lets you test boot and desktop behavior without changing
partitions on your real computer. It cannot replace testing on physical
hardware or show real GPU performance.

## Before you start

1. Download the ISO and checksum file from the same release.
2. Verify the SHA-256 checksum. In PowerShell, for example:

   ```powershell
   Get-FileHash .\OrionOS.iso -Algorithm SHA256
   ```

3. Create a VM with a virtual disk; do not attach your physical system disk.
4. Attach the ISO as a virtual DVD and select it as the boot device.

## Secure Boot in a VM

An experimental OrionOS build may have an unsigned bootloader. If Hyper-V or
VirtualBox reports that the image signature or hash is not allowed, Linux has
not started yet. This message alone does not mean the ISO is corrupted.

For testing, you can disable Secure Boot **in that VM's settings only**. You
do not need to change the firmware settings on your physical computer.

## If boot errors appear

Record the exact error text or take a screenshot. Bootloader/Secure Boot
messages and systemd errors after Linux starts are different stages. Do not
rebuild the kernel unless the logs point to a kernel problem.

<VideoPlaceholder title="Create a VM and boot OrionOS for the first time" />
