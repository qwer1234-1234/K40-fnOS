#!/bin/sh
# Populate /var/lib/rmtfs from THIS phone's modem partitions on first boot.
# No EFS/IMEI/calibration data is shipped in the rootfs image.
set -u
DST=/var/lib/rmtfs
mkdir -p "$DST"
# Fast path: already seeded.
if [ -s "$DST/modemst1.bin" ] && [ -s "$DST/modemst2.bin" ] && \
   [ -s "$DST/fsg.bin" ] && [ -s "$DST/fsc.bin" ] && \
   [ -s "$DST/efs1.bin" ] && [ -s "$DST/efs2.bin" ] && [ -s "$DST/efs3.bin" ]; then
    exit 0
fi
copy_one() {
    label="$1"; out="$2"
    src="/dev/disk/by-partlabel/$label"
    [ -s "$DST/$out" ] && return 0
    if [ ! -e "$src" ]; then
        echo "k40-rmtfs-seed: missing partition $label" >&2
        return 0
    fi
    tmp="$DST/.$out.tmp"
    if dd if="$src" of="$tmp" bs=1M 2>/dev/null && [ -s "$tmp" ]; then
        chmod 0644 "$tmp"
        mv -f "$tmp" "$DST/$out"
        echo "k40-rmtfs-seed: seeded $out from $label"
    else
        rm -f "$tmp"
        echo "k40-rmtfs-seed: failed to copy $label" >&2
    fi
}
i=0
while [ ! -e /dev/disk/by-partlabel/mdm1m9kefs1 ] && [ "$i" -lt 20 ]; do
    sleep 1
    i=$((i + 1))
done
copy_one modemst1 modemst1.bin
copy_one modemst2 modemst2.bin
copy_one fsg fsg.bin
copy_one fsc fsc.bin
copy_one mdm1m9kefs1 efs1.bin
copy_one mdm1m9kefs2 efs2.bin
copy_one mdm1m9kefs3 efs3.bin
exit 0
