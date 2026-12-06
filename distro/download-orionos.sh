#!/usr/bin/env bash

set -euo pipefail

REPOSITORY="ologuymmm89yy-arch/Orion"
IMAGE_NAME="OrionOS-x86_64.iso"
CHECKSUM_NAME="${IMAGE_NAME}.sha256"
API_URL="https://api.github.com/repos/${REPOSITORY}/releases?per_page=100"
OUTPUT_DIR="${1:-${HOME}/Downloads/OrionOS-USB-Kit/Linux}"
LAUNCHER_PATH="${ORION_USB_LAUNCHER:-${BASH_SOURCE[0]}}"

for command in curl python3 sha256sum cat lsblk swapon dd install stat grep mktemp rm; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "Required command not found: $command" >&2
        exit 1
    fi
done

mkdir -p -- "$OUTPUT_DIR"
OUTPUT_DIR="$(cd -- "$OUTPUT_DIR" && pwd)"
shopt -s nullglob
existing_files=("${OUTPUT_DIR}"/OrionOS-x86_64.iso*)
if ((${#existing_files[@]} > 0)) || [[ -e "${OUTPUT_DIR}/orionos-usb.sh" ]]; then
    echo "Refusing to overwrite existing OrionOS download files in ${OUTPUT_DIR}." >&2
    exit 1
fi

WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/orion-download.XXXXXX")"
cleanup() {
    rm -rf -- "$WORK_DIR"
}
trap cleanup EXIT

curl --proto '=https' --tlsv1.2 --fail --location --silent --show-error \
    "$API_URL" -o "${WORK_DIR}/release.json"

mapfile -t ASSETS < <(
    python3 - "${WORK_DIR}/release.json" <<'PY'
import json
import re
import sys

with open(sys.argv[1], encoding="utf-8") as release_file:
    releases = json.load(release_file)

release = next(
    (
        item
        for item in releases
        if re.fullmatch(
            r"orionos-v\d{4}\.\d{2}\.\d{2}(?:\.\d+)?(?:-beta(?:\.\d+)?)?",
            item.get("tag_name", ""),
        )
    ),
    None,
)
if release is None:
    raise SystemExit("No published OrionOS release was found.")

assets = {
    asset["name"]: asset["browser_download_url"]
    for asset in release.get("assets", [])
}
parts = sorted(
    (name, url)
    for name, url in assets.items()
    if re.fullmatch(r"OrionOS-x86_64\.iso\.part-\d{3}", name)
)
checksum = assets.get("OrionOS-x86_64.iso.sha256")

if not parts or checksum is None:
    raise SystemExit("Latest release has no OrionOS ISO parts and checksum.")

for name, url in [*parts, ("OrionOS-x86_64.iso.sha256", checksum)]:
    if not url.startswith("https://github.com/ologuymmm89yy-arch/Orion/releases/download/"):
        raise SystemExit(f"Unexpected release asset URL for {name}.")
    print(f"{name}\t{url}")
PY
)

if ((${#ASSETS[@]} < 2)); then
    echo "Could not find ISO parts and checksum in the latest release." >&2
    exit 1
fi

PARTS=()
for asset in "${ASSETS[@]}"; do
    name="${asset%%$'\t'*}"
    url="${asset#*$'\t'}"
    [[ "$name" =~ ^OrionOS-x86_64\.iso\.part-[0-9]{3}$ ]] && PARTS+=("${WORK_DIR}/${name}")
    curl --proto '=https' --tlsv1.2 --fail --location --silent --show-error \
        "$url" -o "${WORK_DIR}/${name}"
done

cat "${PARTS[@]}" >"${WORK_DIR}/${IMAGE_NAME}"
(
    cd -- "$WORK_DIR"
    sha256sum --check "$CHECKSUM_NAME"
)

for part in "${PARTS[@]}"; do
    mv -- "$part" "$OUTPUT_DIR/"
done
mv -- "${WORK_DIR}/${CHECKSUM_NAME}" "$OUTPUT_DIR/"
mv -- "${WORK_DIR}/${IMAGE_NAME}" "${OUTPUT_DIR}/${IMAGE_NAME}"
install -Dm755 "$LAUNCHER_PATH" "${OUTPUT_DIR}/orionos-usb.sh"

IMAGE_PATH="${OUTPUT_DIR}/${IMAGE_NAME}"
printf 'Verified ISO: %s\n' "$IMAGE_PATH"
printf 'ISO parts, checksum, and launcher are in: %s\n' "$OUTPUT_DIR"

DISK_JSON="$(lsblk --json --bytes --paths --output PATH,TYPE,SIZE,MODEL,TRAN,RM,RO,MOUNTPOINTS)"
ACTIVE_SWAPS="$(swapon --show --noheadings --raw --output NAME)"
USB_ROWS="$(
    python3 -c '
import json
import os
import sys

devices = json.load(sys.stdin)["blockdevices"]
active_swaps = {
    os.path.realpath(line.strip())
    for line in sys.argv[1].splitlines()
    if line.strip()
}

def has_mount_or_active_volume(device):
    if any(device.get("mountpoints") or []):
        return True
    if os.path.realpath(device.get("path", "")) in active_swaps:
        return True
    if device.get("type") in {"crypt", "lvm", "raid0", "raid1", "raid10", "raid5", "raid6", "mpath"}:
        return True
    return any(has_mount_or_active_volume(child) for child in device.get("children") or [])

for device in devices:
    is_usb = str(device.get("tran") or "").lower() == "usb" or bool(device.get("rm"))
    if (
        device.get("type") != "disk"
        or device.get("ro")
        or not is_usb
        or has_mount_or_active_volume(device)
    ):
        continue
    path = device.get("path")
    size = int(device.get("size") or 0)
    if not path or size < int(sys.argv[2]):
        continue
    model = " ".join(str(device.get("model") or "Unknown model").split())
    print(f"{path}\t{size}\t{model} ({size / 1024**3:.1f} GiB)")
' "$ACTIVE_SWAPS" "$(stat -c '%s' "$IMAGE_PATH")" <<<"$DISK_JSON"
)" || {
    echo "Could not safely inspect USB devices. The verified ISO was kept." >&2
    exit 1
}

declare -a USB_PATHS=()
declare -a USB_SIZES=()
declare -a USB_LABELS=()
while IFS=$'\t' read -r device_path device_size device_label; do
    [[ -n "$device_path" ]] || continue
    USB_PATHS+=("$device_path")
    USB_SIZES+=("$device_size")
    USB_LABELS+=("$device_label")
done <<<"$USB_ROWS"

if ((${#USB_PATHS[@]} == 0)); then
    echo "No unmounted, writable USB disks large enough for the ISO were found." >&2
    echo "The verified ISO was kept in: $OUTPUT_DIR" >&2
    exit 1
fi

echo
echo "Eligible USB disks (all data on the selected disk will be erased):"
for index in "${!USB_PATHS[@]}"; do
    printf '  %d) %s - %s\n' "$((index + 1))" "${USB_PATHS[$index]}" "${USB_LABELS[$index]}"
done
echo "Mounted disks, active swap, and active volume mappings are excluded."

read -r -p "Select a USB disk number, or q to stop without writing: " selection
if [[ "$selection" == "q" || "$selection" == "Q" ]]; then
    echo "USB writing cancelled. The verified ISO and its parts were kept."
    exit 0
fi
[[ "$selection" =~ ^[0-9]+$ ]] || {
    echo "Invalid disk selection. The verified ISO was kept." >&2
    exit 1
}
selected_index=$((selection - 1))
((selected_index >= 0 && selected_index < ${#USB_PATHS[@]})) || {
    echo "Disk number is out of range. The verified ISO was kept." >&2
    exit 1
}

target="${USB_PATHS[$selected_index]}"
[[ -b "$target" ]] || {
    echo "Selected device is no longer a block device: $target" >&2
    exit 1
}
[[ "${USB_SIZES[$selected_index]}" -ge "$(stat -c '%s' "$IMAGE_PATH")" ]] || {
    echo "Selected USB disk is smaller than the ISO." >&2
    exit 1
}

printf '\nTarget: %s\nDevice: %s\n' "$target" "${USB_LABELS[$selected_index]}"
echo "WARNING: writing will irreversibly erase every partition and all data on this disk."
echo "Press Ctrl+C during writing to stop; a stopped USB will be incomplete."
read -r -p "Type exactly 'ERASE $target' to continue: " confirmation
if [[ "$confirmation" != "ERASE $target" ]]; then
    echo "Confirmation did not match. No disk changes were made."
    exit 0
fi

if lsblk -nrpo MOUNTPOINTS "$target" | grep -q '[^[:space:]]'; then
    echo "The selected disk has become mounted. Unmount it and run this script again." >&2
    exit 1
fi

current_type="$(lsblk -dnro TYPE "$target")"
current_size="$(lsblk -dnbo SIZE "$target")"
current_transport="$(lsblk -dnro TRAN "$target")"
current_removable="$(lsblk -dnro RM "$target")"
current_read_only="$(lsblk -dnro RO "$target")"
if [[
    "$current_type" != "disk" ||
    ( "${current_transport,,}" != "usb" && "$current_removable" != "1" ) ||
    "$current_read_only" != "0" ||
    "$current_size" -lt "$(stat -c '%s' "$IMAGE_PATH")"
]]; then
    echo "The selected device is no longer an eligible USB disk. No data was written." >&2
    exit 1
fi

if [[ $EUID -ne 0 ]]; then
    command -v sudo >/dev/null 2>&1 || {
        echo "sudo is required to write to a USB disk." >&2
        exit 1
    }
    sudo -v
fi

writing=1
stop_write() {
    if ((writing)); then
        echo "USB writing stopped. The selected disk may be partially overwritten." >&2
    fi
    exit 130
}
trap stop_write INT TERM

echo "Writing OrionOS to $target..."
if [[ $EUID -eq 0 ]]; then
    dd if="$IMAGE_PATH" of="$target" bs=4M status=progress conv=fsync
else
    sudo dd if="$IMAGE_PATH" of="$target" bs=4M status=progress conv=fsync
fi
writing=0
trap - INT TERM
echo "USB creation completed. Safely eject $target before removing it."
