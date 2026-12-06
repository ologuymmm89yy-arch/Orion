#!/usr/bin/env bash

set -euo pipefail

CONFIG_URL="https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/airootfs/usr/share/orion/archinstall/user_configuration.json"
MODULES_URL="https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/modules.json"
MODULE_MANAGER_URL="https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/airootfs/usr/local/bin/orion-modules"

if [[ $EUID -ne 0 ]]; then
    echo "Run this from the official Arch Linux live environment as root." >&2
    echo "Example: bash install-online.sh from the root shell." >&2
    exit 1
fi

if [[ ! -d /sys/firmware/efi ]]; then
    echo "Boot the Arch Linux live environment in UEFI mode first." >&2
    exit 1
fi

for command in archinstall curl python3; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "Required command not found: $command" >&2
        echo "Use the official Arch Linux installation image and connect to the internet." >&2
        exit 1
    fi
done

echo "OrionOS online installation"
echo "This downloads the OrionOS Archinstall profile, not the OrionOS ISO."
echo "Archinstall will ask you to select and configure the target disk."
echo "No disk is selected or erased automatically by this script."
echo
lsblk -p -o NAME,TYPE,SIZE,FSTYPE,MOUNTPOINTS
echo
read -r -p "Type INSTALL to continue to the guided installer: " confirmation
if [[ "$confirmation" != "INSTALL" ]]; then
    echo "Installation cancelled."
    exit 0
fi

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
python3 -m json.tool "${WORK_DIR}/user_configuration.json" >/dev/null
python3 -m json.tool "${WORK_DIR}/modules.json" >/dev/null
chmod 0755 "${WORK_DIR}/orion-modules"
install -Dm755 "${WORK_DIR}/orion-modules" /run/orion-modules
install -Dm644 "${WORK_DIR}/modules.json" /run/orion-modules.json

ORION_MODULES_MANIFEST="${WORK_DIR}/modules.json" \
ORION_ARCHINSTALL_CONFIG="${WORK_DIR}/user_configuration.json" \
"${WORK_DIR}/orion-modules" choose "$WORK_DIR/user_configuration.json" "${WORK_DIR}/orion-modules-config.json"

archinstall --config "${WORK_DIR}/orion-modules-config.json"
