#!/bin/sh
# alioth generic fnOS initramfs
# Locates the fnOS root filesystem by GPT PARTLABEL=fnos_root (fallback: ext4 scan),
# hides Android secondary UFS LUN sde, and chroots into fnOS systemd.
export PATH=/bin:/sbin:/usr/bin:/usr/sbin

ROOT=/mnt/fnos
kmark() { printf 'fnos-init: %s\n' "$1" > /dev/kmsg 2>/dev/null; }

mount -t proc proc /proc 2>/dev/null
mount -t sysfs sysfs /sys 2>/dev/null
mount -t devtmpfs devtmpfs /dev 2>/dev/null
mkdir -p /dev/pts /dev/shm /tmp /run "$ROOT"
mount -t tmpfs tmpfs /tmp 2>/dev/null
mount -t devpts devpts /dev/pts 2>/dev/null
kmark "fs-mounted"

# Hide Android secondary UFS LUN (sde: modem/bluetooth/dsp/spunvm/boot_a/boot_b)
# from fnOS userland so the storage manager does not auto-mount Android partitions.
i=0
while [ -e /sys/block/sde/device/delete ] && [ $i -lt 10 ]; do
  echo 1 > /sys/block/sde/device/delete 2>/dev/null
  sleep 0.3
  i=$((i+1))
done
if [ -e /sys/block/sde ]; then
  kmark "android-sde-hide-failed"
else
  kmark "android-sde-hidden"
fi

setup_gadget() {
  G=/sys/kernel/config/usb_gadget/g1
  mount -t configfs configfs /sys/kernel/config 2>/dev/null
  if [ ! -d "$G" ]; then
    mkdir -p "$G/strings/0x409" "$G/configs/c.1/strings/0x409"
    echo 0x1d6b > "$G/idVendor"; echo 0x0104 > "$G/idProduct"
    echo alioth > "$G/strings/0x409/serialnumber"
    echo kupfer > "$G/strings/0x409/manufacturer"
    echo alioth-fnos-rescue > "$G/strings/0x409/product"
    echo "ACM+NCM" > "$G/configs/c.1/strings/0x409/configuration"
    mkdir -p "$G/functions/acm.usb0"
    ln -s "$G/functions/acm.usb0" "$G/configs/c.1/acm.usb0" 2>/dev/null
    mkdir -p "$G/functions/ncm.usb0"
    ln -s "$G/functions/ncm.usb0" "$G/configs/c.1/ncm.usb0" 2>/dev/null
  fi
  UDC=$(ls /sys/class/udc 2>/dev/null | head -1)
  [ -n "$UDC" ] && echo "$UDC" > "$G/UDC"
}

rescue() {
  echo "=== fnOS init rescue: $1 ===" > /dev/tty0 2>/dev/null
  kmark "rescue: $1"
  setup_gadget 2>/dev/null
  for t in /dev/ttyGS0 /dev/tty0; do
    [ -c "$t" ] && echo "=== RESCUE SHELL: $1 ===" > "$t" 2>/dev/null
  done
  while true; do
    if [ -c /dev/ttyGS0 ]; then
      sh -i < /dev/ttyGS0 > /dev/ttyGS0 2>&1
    else
      sh -i < /dev/tty0 > /dev/tty0 2>&1
    fi
    sleep 1
  done
}

# 1) Find rootfs partition: GPT PARTLABEL=fnos_root (preferred), else ext4 marker scan.
ROOTDEV=""
for try in $(seq 1 30); do
  if [ -b /dev/disk/by-partlabel/fnos_root ]; then
    ROOTDEV=$(readlink -f /dev/disk/by-partlabel/fnos_root 2>/dev/null)
    [ -b "$ROOTDEV" ] && break
  fi
  for u in /sys/class/block/sd*/uevent; do
    [ -f "$u" ] || continue
    if grep -q '^PARTNAME=fnos_root$' "$u" 2>/dev/null; then
      n=$(basename "$(dirname "$u")")
      if [ -b "/dev/$n" ]; then ROOTDEV="/dev/$n"; break; fi
    fi
  done
  [ -n "$ROOTDEV" ] && [ -b "$ROOTDEV" ] && break
  sleep 0.5
done

if [ -z "$ROOTDEV" ]; then
  kmark "partlabel-not-found, scanning ext4"
  for d in /dev/sda*; do
    [ -b "$d" ] || continue
    mount -t ext4 -o ro "$d" "$ROOT" 2>/dev/null || continue
    if [ -x "$ROOT/usr/trim/bin/trim_init" ] || [ -f "$ROOT/etc/k40-fnos-root" ]; then
      umount "$ROOT" 2>/dev/null
      ROOTDEV="$d"
      break
    fi
    umount "$ROOT" 2>/dev/null
  done
fi
[ -n "$ROOTDEV" ] || rescue "fnos_root partition not found"
kmark "rootdev=$ROOTDEV"

OK=0
for try in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
  if mount -t ext4 -o rw "$ROOTDEV" "$ROOT" 2>/dev/null; then OK=1; break; fi
  sleep 1
done
[ "$OK" = "1" ] || rescue "cannot mount fnos_root ext4 ($ROOTDEV)"
kmark "root-mounted"

[ -x "$ROOT/lib/systemd/systemd" ] || [ -L "$ROOT/sbin/init" ] || rescue "/sbin/init missing"
kmark "fnos-root-ready"

# Make fnOS root a real mount point for systemd mount namespaces (ProtectSystem/PrivateTmp)
mount --bind "$ROOT" "$ROOT" 2>/dev/null
mount --make-rprivate "$ROOT" 2>/dev/null
mount --bind /dev "$ROOT/dev" 2>/dev/null
mount --bind /dev/pts "$ROOT/dev/pts" 2>/dev/null
mount --bind /proc "$ROOT/proc" 2>/dev/null
mount --bind /sys "$ROOT/sys" 2>/dev/null
mkdir -p "$ROOT/run" "$ROOT/tmp"
mount -t tmpfs tmpfs "$ROOT/run" 2>/dev/null
mount -t tmpfs tmpfs "$ROOT/tmp" 2>/dev/null
kmark "exec-init"
exec chroot "$ROOT" /sbin/init