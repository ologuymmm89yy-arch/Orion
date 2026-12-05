# OrionOS preview

OrionOS is an experimental Arch Linux live environment and installer for
desktop PCs and VirtualBox testing.

## Download

Download the preview from:

<https://github.com/ologuymmm89yy-arch/Orion/releases/tag/v0.1.0-orionos-vbox>

GitHub limits each release asset to 2 GiB, so the ISO is published as two
parts. Download both parts and the `.sha256` file, then reconstruct the ISO:

```bash
cat OrionOS-2026.12.03-x86_64.iso.part-00 \
    OrionOS-2026.12.03-x86_64.iso.part-01 \
    > OrionOS-2026.12.03-x86_64.iso

sha256sum --check OrionOS-2026.12.03-x86_64.iso.sha256
```

The reconstructed ISO must report the expected SHA-256 recorded in the
checksum file. In Windows PowerShell, do not use `cat` to combine ISO parts:
it treats them as text. From the folder containing both parts and the
checksum, use binary streams instead:

```powershell
$parts = @(
    ".\OrionOS-2026.12.03-x86_64.iso.part-00",
    ".\OrionOS-2026.12.03-x86_64.iso.part-01"
)
$output = ".\OrionOS-2026.12.03-x86_64.iso"

foreach ($part in $parts) {
    if (-not (Test-Path -LiteralPath $part -PathType Leaf)) {
        throw "Missing ISO part: $part"
    }
}

$outputStream = [System.IO.File]::Create($output)
try {
    foreach ($part in $parts) {
        $partStream = [System.IO.File]::OpenRead($part)
        try {
            $partStream.CopyTo($outputStream)
        }
        finally {
            $partStream.Dispose()
        }
    }
}
finally {
    $outputStream.Dispose()
}

$expected = ((Get-Content -Raw ".\OrionOS-2026.12.03-x86_64.iso.sha256").Trim() -split "\s+")[0].ToLowerInvariant()
$actual = (Get-FileHash -LiteralPath $output -Algorithm SHA256).Hash.ToLowerInvariant()
if ($actual -ne $expected) {
    throw "SHA-256 mismatch: expected $expected, got $actual"
}
"SHA-256 verified: $actual"
```

Administrator privileges are not required to combine or verify the files.

## VirtualBox test settings

- Enable EFI.
- Allocate 4 GB RAM from an 8 GB host, or 6–8 GB from a 16 GB host.
- Assign 2–4 CPU cores.
- Create an 60–80 GB dynamically allocated virtual disk.
- Attach the ISO as a virtual optical drive.
- Do not attach the host's real Windows disk.

VirtualBox 3D acceleration cannot reproduce real GPU performance or all
compatibility behavior. Gaming tests should later be repeated on physical
hardware.

## Included tools

- KDE Plasma and SDDM;
- Steam, Lutris, Heroic, Wine and Proton compatibility tools;
- Gamescope, GameMode and MangoHUD;
- ProtonDB and anti-cheat compatibility utility;
- System Monitor and hardware inspection;
- OOM protection with systemd-oomd and earlyoom;
- recovery utilities for boot, initramfs, disks, snapshots and files;
- PowerShell 7 and familiar Orion command aliases.

## Safe testing

No BIOS password or school/device management lock is bypassed. OrionOS
recovery tools operate only with the owner's permissions. Disk selection and
partition changes remain interactive so existing data is not erased by default.

For building or modifying the ISO, see the
[OrionOS build guide](https://github.com/ologuymmm89yy-arch/Orion/blob/main/distro/README.md).
