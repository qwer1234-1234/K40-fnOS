#!/system/bin/sh
# k40 fnOS installer precheck - read only
BB=/tmp/k40-busybox

find_label() {
  label="$1"
  for p in /dev/block/by-name/$label /dev/block/platform/*/by-name/$label /dev/block/platform/*/*/by-name/$label /dev/disk/by-partlabel/$label; do
    if [ -e "$p" ]; then
      r=$(readlink -f "$p" 2>/dev/null)
      if [ -n "$r" ] && [ -b "$r" ]; then echo "$r"; return 0; fi
      if [ -b "$p" ]; then echo "$p"; return 0; fi
    fi
  done
  for u in /sys/class/block/sd*/uevent /sys/class/block/mmcblk*/uevent; do
    [ -f "$u" ] || continue
    if grep -q "^PARTNAME=$label$" "$u" 2>/dev/null; then
      n=$(basename "$(dirname "$u")")
      for d in /dev/block/$n /dev/$n; do
        if [ -b "$d" ]; then echo "$d"; return 0; fi
      done
    fi
  done
  return 1
}

echo "DEVICE=$(getprop ro.product.device 2>/dev/null)"
echo "DEVICE_VENDOR=$(getprop ro.product.vendor.device 2>/dev/null)"
echo "BUILD_PRODUCT=$(getprop ro.build.product 2>/dev/null)"
echo "SLOT_SUFFIX=$(getprop ro.boot.slot_suffix 2>/dev/null)"
echo "UID=$(id -u 2>/dev/null)"
echo "TMP_FREE_KB=$(df -Pk /tmp 2>/dev/null | awk 'NR==2{print $4}')"
echo "TMP_FS=$(df -PT /tmp 2>/dev/null | awk 'NR==2{print $2}')"

ROOTDEV=$(find_label fnos_root || true)
VOLDEV=$(find_label fnos_vol || true)
BOOTA=$(find_label boot_a || true)
BOOTB=$(find_label boot_b || true)

echo "ROOTDEV=$ROOTDEV"
echo "VOLDEV=$VOLDEV"
echo "BOOT_A=$BOOTA"
echo "BOOT_B=$BOOTB"

if [ -n "$ROOTDEV" ]; then
  RNAME=$(basename "$ROOTDEV")
  SZFILE=/sys/class/block/$RNAME/size
  if [ -f "$SZFILE" ]; then echo "ROOT_SECTORS=$(cat $SZFILE)"; fi
  echo "ROOT_BLK=$($BB blkid "$ROOTDEV" 2>/dev/null || true)"
  echo "ROOT_MOUNTED=$($BB mount 2>/dev/null | grep -c " $ROOTDEV " || true)"
fi
if [ -n "$VOLDEV" ]; then
  VNAME=$(basename "$VOLDEV")
  SZFILE=/sys/class/block/$VNAME/size
  if [ -f "$SZFILE" ]; then echo "VOL_SECTORS=$(cat $SZFILE)"; fi
  echo "VOL_BLK=$($BB blkid "$VOLDEV" 2>/dev/null || true)"
fi
echo "PRECHECK_DONE=1"