#!/usr/bin/env bash

set -euo pipefail

REPOSITORY="${ORION_REPOSITORY:-ologuymmm89yy-arch/Orion}"
REF="${ORION_REF:-main}"
RAW_URL="https://raw.githubusercontent.com/${REPOSITORY}/${REF}"
CONFIG_URL="${RAW_URL}/distro/airootfs/usr/share/orion/archinstall/user_configuration.json"
MODULES_URL="${RAW_URL}/distro/modules.json"
MODULE_MANAGER_URL="${RAW_URL}/distro/airootfs/usr/local/bin/orion-modules"
INSTALLER_URL="${RAW_URL}/distro/airootfs/usr/local/bin/orion-install"

if [[ $EUID -ne 0 ]]; then
    echo "Run this from the official Arch Linux live environment as root." >&2
    echo "Example: bash install-online.sh from the root shell." >&2
    exit 1
fi

for command in curl lsblk pacman python3 swapon; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "Required command not found: $command" >&2
        echo "Use the official Arch Linux installation image and connect to the internet." >&2
        exit 1
    fi
done

if ! command -v dialog >/dev/null 2>&1; then
    echo "Installing the Orion Setup dialog interface from the official Arch repositories."
    pacman -Sy --noconfirm --needed dialog
fi

echo "OrionOS online installation"
echo "This downloads Orion Setup and its Archinstall profile, not the OrionOS ISO."
echo

WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/orion-online-install.XXXXXX")"
cleanup() {
    rm -rf -- "$WORK_DIR"
}
trap cleanup EXIT

curl --proto '=https' --tlsv1.2 --fail --location --silent --show-error \
    "$CONFIG_URL" -o "${WORK_DIR}/user_configuration.json"
curl --proto '=https' --tlsv1.2 --fail --location --silent --show-error \
    "$MODULES_URL" -o "${WORK_DIR}/modules.json"
curl --proto '=https' --tlsv1.2 --fail --location --silent --show-error \
    "$MODULE_MANAGER_URL" -o "${WORK_DIR}/orion-modules"
curl --proto '=https' --tlsv1.2 --fail --location --silent --show-error \
    "$INSTALLER_URL" -o "${WORK_DIR}/orion-install"
python3 -m json.tool "${WORK_DIR}/user_configuration.json" >/dev/null
python3 -m json.tool "${WORK_DIR}/modules.json" >/dev/null
bash -n "${WORK_DIR}/orion-modules"
bash -n "${WORK_DIR}/orion-install"
chmod 0755 "${WORK_DIR}/orion-modules" "${WORK_DIR}/orion-install"

ORION_ARCHINSTALL_CONFIG="${WORK_DIR}/user_configuration.json" \
ORION_MODULES_MANIFEST="${WORK_DIR}/modules.json" \
ORION_MODULES_MANAGER="${WORK_DIR}/orion-modules" \
    "${WORK_DIR}/orion-install"
