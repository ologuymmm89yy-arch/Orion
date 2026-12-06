#!/usr/bin/env bash

set -euo pipefail

SCRIPT_URL="https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/download-orionos.sh"

for command in curl realpath mktemp rm; do
    command -v "$command" >/dev/null 2>&1 || {
        echo "Required command not found: $command" >&2
        exit 1
    }
done

WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/orionos-usb.XXXXXX")"
trap 'rm -rf -- "$WORK_DIR"' EXIT

curl --proto '=https' --tlsv1.2 --fail --location --silent --show-error \
    "$SCRIPT_URL" -o "${WORK_DIR}/download-orionos.sh"
bash -n "${WORK_DIR}/download-orionos.sh"

ORION_USB_LAUNCHER="$(realpath -- "$0")" \
    bash "${WORK_DIR}/download-orionos.sh" "$@"
