#!/system/bin/sh
# k40 fnOS rootfs restore script (runs in TWRP via adb shell stdin)
# Args: $1 = rootfs block device (PARTLABEL=fnos_root)
# Reads gzip tar rootfs archive from stdin and extracts onto the EXISTING ext4 partition.
# It does NOT partition or format any block device.
BB=/tmp/k40-busybox
DEV="$1"
MNT=/mnt/k40_fnroot

if [ -z "$DEV" ] || [ ! -b "$DEV" ]; then
  echo "ERR: rootfs block device missing: $DEV"
  exit 2
fi
# Safety: confirm the block device is the GPT fnos_root partition
PNAME=""
for u in /sys/class/block/$(basename "$DEV")/uevent; do
  [ -f "$u" ] || continue
  PNAME=$(grep '^PARTNAME=' "$u" | cut -d= -f2-)
done
if [ "$PNAME" != "fnos_root" ]; then
  BYNAME=$(readlink -f /dev/block/by-name/fnos_root 2>/dev/null || true)
  TARGET=$(readlink -f "$DEV" 2>/dev/null || true)
  if [ "$PNAME" = "" ] && [ -n "$BYNAME" ] && [ "$BYNAME" = "$TARGET" ]; then
    PNAME="fnos_root"
  fi
fi
if [ "$PNAME" != "fnos_root" ]; then
  echo "ERR: target $DEV PARTNAME is '$PNAME', expected fnos_root; refusing to write"
  exit 3
fi

$BB mkdir -p "$MNT"
$BB umount "$MNT" 2>/dev/null || true
if ! $BB mount -t ext4 -o rw "$DEV" "$MNT"; then
  echo "ERR: cannot mount $DEV as ext4 (partition must be pre-formatted ext4)"
  exit 4
fi
echo "MOUNTED $DEV -> $MNT"

# Clear old contents on the fnos_root partition only (keeps the filesystem itself)
for x in "$MNT"/* "$MNT"/.[!.]* "$MNT"/..?*; do
  [ -e "$x" ] || [ -L "$x" ] || continue
  $BB rm -rf "$x"
done

echo "EXTRACTING_STDIN"
if ! $BB tar -xzf - -C "$MNT" --numeric-owner; then
  echo "ERR: tar extract failed"
  $BB umount "$MNT" 2>/dev/null || true
  exit 5
fi
$BB mkdir -p "$MNT/vol1" "$MNT/vol00" "$MNT/tmp" "$MNT/run" "$MNT/dev" "$MNT/dev/pts" "$MNT/dev/shm" "$MNT/proc" "$MNT/sys" "$MNT/mnt" "$MNT/media"
$BB chmod 755 "$MNT/vol1" "$MNT/mnt" "$MNT/media" 2>/dev/null || true
$BB chmod 1777 "$MNT/tmp" "$MNT/run" "$MNT/dev/shm" 2>/dev/null || true
$BB chmod 000 "$MNT/vol00" 2>/dev/null || true
$BB sync
$BB umount "$MNT" 2>/dev/null || true
echo "RESTORE_OK"