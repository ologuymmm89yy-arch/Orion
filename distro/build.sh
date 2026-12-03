#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="${1:-${SCRIPT_DIR}/out}"
RELENG_PROFILE="/usr/share/archiso/configs/releng"

if [[ $EUID -ne 0 ]]; then
    echo "Build OrionOS as root: sudo ./distro/build.sh [output-dir]" >&2
    exit 1
fi

if ! command -v mkarchiso >/dev/null 2>&1; then
    echo "Install archiso first: pacman -S archiso" >&2
    exit 1
fi

if [[ ! -d "$RELENG_PROFILE" ]]; then
    echo "Archiso releng profile not found at $RELENG_PROFILE." >&2
    echo "Install archiso first: pacman -S archiso" >&2
    exit 1
fi

BUILD_ROOT="$(mktemp -d "${TMPDIR:-/var/tmp}/orion-archiso.XXXXXX")"
PROFILE_DIR="${BUILD_ROOT}/profile"
WORK_DIR="${BUILD_ROOT}/work"

mkdir -p "$PROFILE_DIR" "$OUTPUT_DIR"
cp -a "${RELENG_PROFILE}/." "$PROFILE_DIR/"
cp -a "${SCRIPT_DIR}/airootfs/." "$PROFILE_DIR/airootfs/"
cp "${SCRIPT_DIR}/profiledef.sh" \
    "${SCRIPT_DIR}/packages.x86_64" \
    "${SCRIPT_DIR}/pacman.conf" \
    "$PROFILE_DIR/"

cleanup() {
    local status=$?
    if [[ $status -eq 0 ]]; then
        rm -rf -- "$BUILD_ROOT"
    else
        echo "Build workspace retained for troubleshooting: $BUILD_ROOT" >&2
    fi
}
trap cleanup EXIT

mkarchiso -v -w "$WORK_DIR" -o "$OUTPUT_DIR" "$PROFILE_DIR"
