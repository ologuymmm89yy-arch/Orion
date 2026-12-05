# Optional security profile

This profile is excluded from the default OrionOS ISO. Build an ISO with the
ClamAV and YARA tools by setting `ORION_SECURITY_PROFILE=core`:

```bash
sudo env ORION_SECURITY_PROFILE=core ./distro/build.sh
```

The profile enables the ClamAV signature updater at boot. Its systemd unit is
configured with low CPU and disk I/O priority, so normal applications and games
get priority when they need resources. Orion File Scan and
`orion-scan [path ...]` run scans only on request, at idle CPU/I/O priority, and report
detections without automatically deleting files. YARA is included as a
rule-based analysis tool; no third-party rules are downloaded or enabled by
default. The profile also adds ClamAV and YARA to the guided installer's
package selection and configures the updater with the same low-priority policy
in the installed system.

The other proposed components are not folded into the ISO build yet:

- **Suricata** needs an explicit network capture mode and ruleset; inline
  blocking could interfere with network play.
- **Falco** needs a supported kernel driver and rules configuration.
- **Wazuh agent** needs a Wazuh manager to enroll with. The agent is available
  in the AUR, not the official Arch repositories.

Their package names are recorded in `aur-packages.review-required.x86_64` for
future review. These AUR packages are not fetched or built automatically.
These are separate integration tasks, not background services to enable
blindly. The optional core packages come from the official Arch repositories.
