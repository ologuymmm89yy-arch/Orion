#!/usr/bin/env bash

set -euo pipefail

REPOSITORY="ologuymmm89yy-arch/Orion"
IMAGE_NAME="OrionOS-x86_64.iso"
CHECKSUM_NAME="${IMAGE_NAME}.sha256"
API_URL="https://api.github.com/repos/${REPOSITORY}/releases/latest"
OUTPUT_DIR="${1:-${PWD}/OrionOS-download-$(date +%Y%m%d-%H%M%S)}"

for command in curl python3 sha256sum cat; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "Required command not found: $command" >&2
        exit 1
    fi
done

mkdir -p -- "$OUTPUT_DIR"
OUTPUT_DIR="$(cd -- "$OUTPUT_DIR" && pwd)"
shopt -s nullglob
existing_files=("${OUTPUT_DIR}"/OrionOS-x86_64.iso*)
if ((${#existing_files[@]} > 0)); then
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
    release = json.load(release_file)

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

printf 'Verified ISO: %s\n' "${OUTPUT_DIR}/${IMAGE_NAME}"
printf 'Release parts and checksum are in: %s\n' "$OUTPUT_DIR"
