#!/bin/bash
# Initialize /dev/zram0 as compressed swap. Kernel on K40 already has
# CONFIG_ZRAM=y + zstd built-in; only the block device needs provisioning.
set -euo pipefail

DEV=/dev/zram0
SYS=/sys/block/zram0

[ -b "$DEV" ] || exit 0

if swapon --show=NAME --noheadings 2>/dev/null | grep -qx "$DEV"; then
    exit 0
fi

if [ "$(cat "$SYS/disksize" 2>/dev/null || echo 0)" != "0" ]; then
    swapoff "$DEV" 2>/dev/null || true
    echo 1 > "$SYS/reset" 2>/dev/null || true
fi

if [ -w "$SYS/comp_algorithm" ] && grep -qw zstd "$SYS/comp_algorithm"; then
    echo zstd > "$SYS/comp_algorithm"
fi

# Use 50% of RAM, capped at 4 GiB and floored at 512 MiB.
mem_kb=$(awk '/^MemTotal:/{print $2}' /proc/meminfo)
size_bytes=$(( mem_kb * 1024 / 2 ))
cap_bytes=$(( 4 * 1024 * 1024 * 1024 ))
min_bytes=$(( 512 * 1024 * 1024 ))
[ "$size_bytes" -gt "$cap_bytes" ] && size_bytes=$cap_bytes
[ "$size_bytes" -lt "$min_bytes" ] && size_bytes=$min_bytes

echo "$size_bytes" > "$SYS/disksize"
mkswap "$DEV" >/dev/null
swapon -p 100 "$DEV"

echo "zram0 ready: $(( size_bytes / 1024 / 1024 )) MiB, compression=$(cat "$SYS/comp_algorithm")"