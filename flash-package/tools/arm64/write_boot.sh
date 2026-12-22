#!/system/bin/sh
# Write boot image to selected slot (device-side helper, runs in TWRP via adb shell)
# Args: $1 = boot block device, $2 = boot image path on device
BB=/tmp/k40-busybox
DEV="$1"
IMG="$2"
if [ -z "$DEV" ] || [ ! -b "$DEV" ]; then echo "ERR: boot device missing: $DEV"; exit 2; fi
if [ -z "$IMG" ] || [ ! -f "$IMG" ]; then echo "ERR: boot image missing: $IMG"; exit 3; fi
NAME=""
for u in /sys/class/block/$(basename "$DEV")/uevent; do
  [ -f "$u" ] || continue
  NAME=$(grep '^PARTNAME=' "$u" | cut -d= -f2-)
done
if [ "$NAME" != "boot_a" ] && [ "$NAME" != "boot_b" ]; then
  # old kernel fallback via by-name symlink
  BYA=$(readlink -f /dev/block/by-name/boot_a 2>/dev/null || true)
  BYB=$(readlink -f /dev/block/by-name/boot_b 2>/dev/null || true)
  TARGET=$(readlink -f "$DEV" 2>/dev/null || true)
  if [ -n "$TARGET" ] && [ "$TARGET" = "$BYA" ]; then NAME="boot_a"; fi
  if [ -n "$TARGET" ] && [ "$TARGET" = "$BYB" ]; then NAME="boot_b"; fi
fi
if [ "$NAME" != "boot_a" ] && [ "$NAME" != "boot_b" ]; then
  echo "ERR: target $DEV PARTNAME is '$NAME', not boot_a/boot_b"; exit 4
fi
$BB dd if="$IMG" of="$DEV" bs=1M conv=fsync || exit 5
$BB sync
echo "BOOT_OK $NAME"