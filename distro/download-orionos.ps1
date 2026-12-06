param(
    [string]$OutputDirectory,
    [switch]$OpenRufus
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$repository = "ologuymmm89yy-arch/Orion"
$imageName = "OrionOS-x86_64.iso"
$checksumName = "$imageName.sha256"

if (-not $OutputDirectory) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $OutputDirectory = Join-Path $HOME "Downloads/OrionOS-download-$stamp"
}

$OutputDirectory = [System.IO.Path]::GetFullPath($OutputDirectory)
if (Test-Path -LiteralPath $OutputDirectory) {
    throw "Output folder already exists: $OutputDirectory. Choose a new folder."
}

$parentDirectory = Split-Path -Parent $OutputDirectory
$null = New-Item -ItemType Directory -Force -Path $parentDirectory
$null = New-Item -ItemType Directory -Path $OutputDirectory
$apiUrl = "https://api.github.com/repos/$repository/releases/latest"
$release = Invoke-RestMethod -Uri $apiUrl -Headers @{
    Accept = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2022-11-28"
    "User-Agent" = "OrionOS-Downloader"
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

if ($OpenRufus) {
    $rufus = Get-Command "rufus.exe" -ErrorAction SilentlyContinue
    if ($rufus) {
        Start-Process -FilePath $rufus.Source
    }
    else {
        Start-Process "https://rufus.ie/"
    }
}
