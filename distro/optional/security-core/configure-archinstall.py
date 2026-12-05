#!/usr/bin/env python3

import base64
import json
import shlex
import sys
from pathlib import Path

if len(sys.argv) != 5:
    raise SystemExit(
        "Usage: configure-archinstall.py CONFIGURATION RESOURCE_DROPIN SCANNER DESKTOP"
    )

configuration_path, *payload_paths = map(Path, sys.argv[1:])
configuration = json.loads(configuration_path.read_text())

for package in ("clamav", "yara"):
    if package not in configuration["packages"]:
        configuration["packages"].append(package)

destinations = (
    "/etc/systemd/system/clamav-freshclam.service.d/orion-resources.conf",
    "/usr/local/bin/orion-scan",
    "/usr/share/applications/orion-scan.desktop",
)
modes = ("0644", "0755", "0644")
commands = [
    "set -euo pipefail",
    "temporary=''",
    "trap 'rm -f -- \"${temporary:-}\"' EXIT",
]

for source, destination, mode in zip(
    payload_paths, destinations, modes, strict=True
):
    encoded = base64.b64encode(source.read_bytes()).decode("ascii")
    commands.extend(
        (
            'temporary="$(mktemp)"',
            f"printf '%s' {shlex.quote(encoded)} | base64 -d > \"$temporary\"",
            f"install -D -m {mode} \"$temporary\" {shlex.quote(destination)}",
            'rm -f -- "$temporary"',
        )
    )

commands.append("systemctl enable clamav-freshclam.service")
configuration.setdefault("custom_commands", []).append(
    "bash -c " + shlex.quote("\n".join(commands))
)
configuration_path.write_text(json.dumps(configuration, indent=2) + "\n")
