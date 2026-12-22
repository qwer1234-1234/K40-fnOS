#!/bin/bash
set -euo pipefail
R="${1:-/tmp/fnos-pkg/rootfs}"
mkdir -p "$R/usr/local/bin"
cat > "$R/usr/local/bin/k40-assemble-md.sh" <<'EOF'
#!/bin/sh
# Assemble the fnOS storage-pool md array from the fnos_vol partition before trim_init.
# Works for any K40 partition numbering by locating PARTLABEL=fnos_vol.
DEV=""
for i in $(seq 1 50); do
  if [ -b /dev/disk/by-partlabel/fnos_vol ]; then
    DEV=$(readlink -f /dev/disk/by-partlabel/fnos_vol 2>/dev/null)
    [ -b "$DEV" ] && break
  fi
  for u in /sys/class/block/sd*/uevent; do
    [ -f "$u" ] || continue
    if grep -q '^PARTNAME=fnos_vol$' "$u" 2>/dev/null; then
      n=$(basename "$(dirname "$u")")
      if [ -b "/dev/$n" ]; then DEV="/dev/$n"; break; fi
    fi
  done
  [ -n "$DEV" ] && [ -b "$DEV" ] && break
  sleep 0.2
done
if [ -z "$DEV" ] || [ ! -b "$DEV" ]; then
  echo "k40-assemble-md: fnos_vol partition not found (fresh install before pool creation?)"
  exit 0
fi
echo "k40-assemble-md: fnos_vol=$DEV"
# If partition has no md superblock yet (fresh blank pool partition), do nothing and succeed.
if ! /usr/trim/bin/mdadm --examine "$DEV" >/dev/null 2>&1; then
  echo "k40-assemble-md: no md superblock on $DEV, skip"
  exit 0
fi
/usr/trim/bin/mdadm --assemble --scan >/dev/null 2>&1 || true
if [ -b /dev/md0 ] || [ -b /dev/md127 ]; then
  echo "k40-assemble-md: assembled md array"
  exit 0
fi
/usr/trim/bin/mdadm --assemble --run /dev/md0 "$DEV" >/dev/null 2>&1 || true
sleep 1
if [ -b /dev/md0 ] || [ -b /dev/md127 ]; then
  echo "k40-assemble-md: assembled md array (direct)"
else
  echo "k40-assemble-md: direct assemble did not create md node; continuing"
fi
exit 0
EOF
chmod 755 "$R/usr/local/bin/k40-assemble-md.sh"
cat > "$R/etc/systemd/system/k40-assemble-md.service" <<'EOF'
[Unit]
Description=K40 assemble fnOS RAID array early (PARTLABEL fnos_vol)
After=systemd-udev-settle.service local-fs.target systemd-modules-load.service
Before=trim_init.service

[Service]
Type=oneshot
ExecStartPre=-/usr/sbin/modprobe md_mod
ExecStartPre=-/usr/sbin/modprobe raid1
ExecStart=/usr/local/bin/k40-assemble-md.sh
RemainAfterExit=yes
TimeoutStartSec=35
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=sysinit.target
EOF
mkdir -p "$R/proc" "$R/sys" "$R/dev" "$R/dev/pts" "$R/dev/shm" "$R/run" "$R/tmp" "$R/mnt" "$R/media" "$R/vol1" "$R/vol00" "$R/boot" "$R/var/log" "$R/var/tmp" "$R/usr/local/apps/@apptemp"
chmod 755 "$R/proc" "$R/sys" "$R/dev" "$R/mnt" "$R/media" "$R/vol1" "$R/boot" "$R/var/log" "$R/var/tmp"
chmod 1777 "$R/run" "$R/tmp" "$R/dev/shm"
chmod 000 "$R/vol00"
echo "generic fnos rootfs" > "$R/etc/k40-fnos-root"
# show key support files
echo "=== modules ==="
ls "$R/lib/modules/7.2.2-alioth/kernel/drivers/media/platform/qcom/venus" 2>/dev/null | head
ls -l "$R/lib/modules/7.2.2-alioth/kernel/drivers/md/md-mod.ko" 2>/dev/null || true
echo "=== firmware ==="
ls "$R/lib/firmware/sdx55m" 2>/dev/null | wc -l
ls -l "$R/lib/firmware/qcom/a650_gmu.bin" "$R/lib/firmware/ath11k" 2>/dev/null | head -5
echo "=== hardcoded left ==="
grep -R -l -E '/dev/sda36|/dev/sda37|/var/lib/fnos/rootfs' "$R/etc" "$R/usr/local" "$R/usr/trim/etc" 2>/dev/null | head -20 || true
echo "=== enabled wants ==="
ls -l "$R/etc/systemd/system/multi-user.target.wants" | wc -l
ls -l "$R/etc/systemd/system/sysinit.target.wants/k40-assemble-md.service" "$R/etc/systemd/system/timers.target.wants/k40-wait-mhi.timer" 2>&1
