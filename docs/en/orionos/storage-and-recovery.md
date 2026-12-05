# Storage and recovery

OrionOS includes Partition Manager and GParted for partitions, GSmartControl
and `smartmontools` for SMART diagnostics, and tools for filesystems, backups,
and recovery.

## Before changing a disk

- Back up important data to a separate device.
- Confirm the disk by its model and capacity before selecting it.
- Do not format or repartition a disk unless you understand the selected
  device and the operation.
- Filesystem checks and repairs usually require the target partition to be
  unmounted. Do not run them on a mounted system filesystem.

SMART status is useful for diagnostics, but it cannot guarantee a disk is
healthy or that your data is safe. If a drive may be failing, minimize writes
to it and, if possible, create an image on another drive.

## Recovery

Tools such as GNU ddrescue and TestDisk require care when choosing the source
and destination. Save recovered files to another disk, not the one you are
trying to recover.

If you are unsure, stop before formatting or writing to the original drive
and ask for help.

<VideoPlaceholder
  title="Data Recovery on a Formatted Drive with TestDisk"
  video-id="jhWbSM-630E"
/>
