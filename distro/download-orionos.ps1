param(
    [string]$OutputDirectory,
    [string]$LauncherPath,
    [switch]$OpenRufus
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$repository = "ologuymmm89yy-arch/Orion"
$imageName = "OrionOS-x86_64.iso"
$checksumName = "$imageName.sha256"

if (-not $OutputDirectory) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $OutputDirectory = Join-Path $HOME "Downloads/OrionOS-USB-Kit/Windows/OrionOS-download-$stamp"
}

$OutputDirectory = [System.IO.Path]::GetFullPath($OutputDirectory)
if (Test-Path -LiteralPath $OutputDirectory) {
    throw "Output folder already exists: $OutputDirectory. Choose a new folder."
}

$parentDirectory = Split-Path -Parent $OutputDirectory
$null = New-Item -ItemType Directory -Force -Path $parentDirectory
$null = New-Item -ItemType Directory -Path $OutputDirectory
$apiUrl = "https://api.github.com/repos/$repository/releases?per_page=100"
$releases = Invoke-RestMethod -Uri $apiUrl -Headers @{
    Accept = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2022-11-28"
    "User-Agent" = "OrionOS-Downloader"
}
$release = $releases |
    Where-Object {
        $_.tag_name -match '^orionos-v\d{4}\.\d{2}\.\d{2}(\.\d+)?(-beta(\.\d+)?)?$'
    } |
    Select-Object -First 1
if (-not $release) {
    throw "No published OrionOS release was found."
}

$parts = @(
    $release.assets |
        Where-Object { $_.name -match '^OrionOS-x86_64\.iso\.part-\d{3}$' } |
        Sort-Object name
)
$checksumAsset = $release.assets |
    Where-Object { $_.name -eq $checksumName } |
    Select-Object -First 1

if ($parts.Count -eq 0 -or -not $checksumAsset) {
    throw "Latest release has no OrionOS ISO parts and checksum."
}

$checksumUri = [Uri]$checksumAsset.browser_download_url
if (
    $checksumUri.Scheme -ne "https" -or
    -not $checksumUri.AbsoluteUri.StartsWith("https://github.com/$repository/releases/download/")
) {
    throw "Unexpected checksum download URL."
}
Invoke-WebRequest -UseBasicParsing -Uri $checksumUri -OutFile (Join-Path $OutputDirectory $checksumName)

$downloadedParts = [System.Collections.Generic.List[string]]::new()
foreach ($part in $parts) {
    $partUri = [Uri]$part.browser_download_url
    if (
        $partUri.Scheme -ne "https" -or
        -not $partUri.AbsoluteUri.StartsWith("https://github.com/$repository/releases/download/")
    ) {
        throw "Unexpected ISO part download URL."
    }

    $partPath = Join-Path $OutputDirectory $part.name
    Invoke-WebRequest -UseBasicParsing -Uri $partUri -OutFile $partPath
    $downloadedParts.Add($partPath)
}

$imagePath = Join-Path $OutputDirectory $imageName
$outputStream = [System.IO.File]::Open(
    $imagePath,
    [System.IO.FileMode]::CreateNew,
    [System.IO.FileAccess]::Write
)
try {
    foreach ($partPath in $downloadedParts) {
        $inputStream = [System.IO.File]::OpenRead($partPath)
        try {
            $inputStream.CopyTo($outputStream)
        }
        finally {
            $inputStream.Dispose()
        }
    }
}
finally {
    $outputStream.Dispose()
}

$checksumText = Get-Content -LiteralPath (Join-Path $OutputDirectory $checksumName) -Raw
if ($checksumText -match '^([0-9a-fA-F]{64})\s+OrionOS-x86_64\.iso\s*$') {
    $expectedHash = $Matches[1]
}
else {
    Remove-Item -LiteralPath $imagePath
    throw "The release checksum file has an invalid format."
}
$actualHash = (Get-FileHash -LiteralPath $imagePath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($actualHash -ne $expectedHash.ToLowerInvariant()) {
    Remove-Item -LiteralPath $imagePath
    throw "SHA-256 verification failed. Do not write this image to USB."
}

Write-Host "Verified ISO: $imagePath"
Write-Host "Release parts and checksum are in: $OutputDirectory"

if ($LauncherPath) {
    if (-not (Test-Path -LiteralPath $LauncherPath -PathType Leaf)) {
        throw "The Windows launcher was not found: $LauncherPath"
    }
    Copy-Item -LiteralPath $LauncherPath -Destination (Join-Path $OutputDirectory "orionos-usb.bat")
}

if ($OpenRufus) {
    $rufus = Get-Command "rufus.exe" -ErrorAction SilentlyContinue
    if ($rufus) {
        Start-Process -FilePath $rufus.Source
    }
    else {
        Start-Process "https://rufus.ie/"
    }
    exit 0
}

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Writing a USB requires administrator rights. Right-click start.bat and choose 'Run as administrator'. The verified ISO was kept."
}

$imageSize = (Get-Item -LiteralPath $imagePath).Length
$usbDisks = @(
    Get-Disk |
        Where-Object {
            $_.BusType.ToString() -eq "USB" -and
            -not $_.IsBoot -and
            -not $_.IsSystem -and
            -not $_.IsReadOnly -and
            -not $_.IsOffline -and
            $_.Size -ge $imageSize
        } |
        Sort-Object Number
)

if ($usbDisks.Count -eq 0) {
    throw "No writable USB disks large enough for the ISO were found. The verified ISO was kept."
}

Write-Host ""
Write-Host "Eligible USB disks (all data on the selected disk will be erased):"
$usbDisks |
    Select-Object Number, FriendlyName, SerialNumber,
        @{Name = "SizeGiB"; Expression = { [Math]::Round($_.Size / 1GB, 1) }} |
    Format-Table -AutoSize

$diskNumberText = Read-Host "Enter the USB disk number, or q to stop without writing"
if ($diskNumberText -eq "q") {
    Write-Host "USB writing cancelled. The verified ISO and its parts were kept."
    exit 0
}

$diskNumber = 0
if (-not [int]::TryParse($diskNumberText, [ref]$diskNumber)) {
    throw "Invalid disk number. The verified ISO was kept."
}

$disk = Get-Disk -Number $diskNumber -ErrorAction Stop
if (
    $disk.BusType.ToString() -ne "USB" -or
    $disk.IsBoot -or
    $disk.IsSystem -or
    $disk.IsReadOnly -or
    $disk.IsOffline -or
    $disk.Size -lt $imageSize
) {
    throw "The selected device is not an eligible USB disk. No data was written."
}
$selectedDiskUniqueId = [string]$disk.UniqueId
$selectedDiskSerial = [string]$disk.SerialNumber
$selectedDiskPath = [string]$disk.Path

Write-Host ""
Write-Host "Selected disk:"
$disk |
    Select-Object Number, FriendlyName, SerialNumber,
        @{Name = "SizeGiB"; Expression = { [Math]::Round($_.Size / 1GB, 1) }} |
    Format-List
Write-Warning "Writing will irreversibly erase every partition and all data on this disk."
Write-Host "Press Ctrl+C during writing to stop. A stopped USB will be incomplete."
$confirmation = Read-Host "Type exactly 'ERASE DISK $diskNumber' to continue"
if ($confirmation -cne "ERASE DISK $diskNumber") {
    Write-Host "Confirmation did not match. No disk changes were made."
    exit 0
}

$disk = Get-Disk -Number $diskNumber -ErrorAction Stop
if (
    $disk.BusType.ToString() -ne "USB" -or
    $disk.IsBoot -or
    $disk.IsSystem -or
    $disk.IsReadOnly -or
    $disk.IsOffline -or
    $disk.Size -lt $imageSize -or
    [string]$disk.UniqueId -ne $selectedDiskUniqueId -or
    [string]$disk.SerialNumber -ne $selectedDiskSerial -or
    [string]$disk.Path -ne $selectedDiskPath
) {
    throw "The selected USB disk changed before unmounting. No disk changes were made."
}

$mountvol = Join-Path $env:SystemRoot "System32/mountvol.exe"
foreach ($partition in @(Get-Partition -DiskNumber $disk.Number -ErrorAction Stop)) {
    $mountPoints = @(
        $partition.AccessPaths |
            Where-Object {
                $_ -and $_ -notmatch '^\\\\\?\\Volume\{[^}]+\}\\$'
            }
    )
    foreach ($mountPoint in $mountPoints) {
        & $mountvol $mountPoint /p
        if ($LASTEXITCODE -ne 0) {
            throw "Could not unmount $mountPoint. No ISO data was written."
        }
    }
}

$remainingMounts = @(
    foreach ($partition in (Get-Partition -DiskNumber $disk.Number -ErrorAction Stop)) {
        $partition.AccessPaths |
            Where-Object {
                $_ -and $_ -notmatch '^\\\\\?\\Volume\{[^}]+\}\\$'
            }
    }
)
if ($remainingMounts.Count -gt 0) {
    throw "The USB still has mounted volumes. No ISO data was written."
}

$disk = Get-Disk -Number $diskNumber -ErrorAction Stop
if (
    $disk.BusType.ToString() -ne "USB" -or
    $disk.IsBoot -or
    $disk.IsSystem -or
    $disk.IsReadOnly -or
    $disk.IsOffline -or
    $disk.Size -lt $imageSize -or
    [string]$disk.UniqueId -ne $selectedDiskUniqueId -or
    [string]$disk.SerialNumber -ne $selectedDiskSerial -or
    [string]$disk.Path -ne $selectedDiskPath
) {
    throw "The selected USB disk changed state. No ISO data was written."
}

$ProgressPreference = "Continue"
$physicalDrive = "\\.\PhysicalDrive$diskNumber"
$inputStream = [System.IO.File]::OpenRead($imagePath)
$diskStream = $null
$writeStarted = $false
$written = 0L
$buffer = [byte[]]::new(4MB)

try {
    $diskStream = [System.IO.File]::Open(
        $physicalDrive,
        [System.IO.FileMode]::Open,
        [System.IO.FileAccess]::Write,
        [System.IO.FileShare]::None,
        $buffer.Length,
        [System.IO.FileOptions]::WriteThrough
    )
    $writeStarted = $true

    while (($bytesRead = $inputStream.Read($buffer, 0, $buffer.Length)) -gt 0) {
        $diskStream.Write($buffer, 0, $bytesRead)
        $written += $bytesRead
        $percentage = [int][Math]::Min(100, [Math]::Floor(100 * $written / $imageSize))
        Write-Progress -Activity "Writing OrionOS to USB" `
            -Status "$percentage% - $([Math]::Round($written / 1GB, 2)) / $([Math]::Round($imageSize / 1GB, 2)) GiB" `
            -PercentComplete $percentage
    }

    $diskStream.Flush($true)
}
catch {
    if ($writeStarted) {
        Write-Warning "The write did not finish. The USB may be partially overwritten and must not be used to boot."
    }
    throw
}
finally {
    if ($diskStream) {
        $diskStream.Dispose()
    }
    $inputStream.Dispose()
    Write-Progress -Activity "Writing OrionOS to USB" -Completed
}

Write-Host "USB creation completed. Safely eject the drive before removing it."
