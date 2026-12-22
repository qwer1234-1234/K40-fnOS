#!/bin/bash
# Rebuild boot-fnos-generic.img from an unpacked initramfs directory and a source boot image.
# Usage:
#   RD_SRC=/path/to/ramdisk-dir SRC_BOOT=/path/to/boot-dualboot-43.img ./build_boot_generic.sh [out.img]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
: "${RD_SRC:?set RD_SRC to the unpacked initramfs directory}"
: "${SRC_BOOT:?set SRC_BOOT to the source Android boot image}"
OUT="${1:-$PWD/boot-fnos-generic.img}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
NEW_RD="$TMP_DIR/ramdisk-fnos-generic.bin"

cp -f "$SCRIPT_DIR/init_fnos_generic.sh" "$RD_SRC/init"
sed -i 's/\r$//' "$RD_SRC/init"
chmod 755 "$RD_SRC/init"
for a in tar gzip gunzip dd sync umount readlink realpath mkdir chmod sh grep sleep seq basename dirname; do
  [ -e "$RD_SRC/bin/$a" ] || ln -s busybox "$RD_SRC/bin/$a"
done
( cd "$RD_SRC" && find . -print0 | cpio --null -o -H newc 2>/dev/null | gzip -9 -n > "$NEW_RD" )

python3 - "$SRC_BOOT" "$OUT" "$NEW_RD" <<'PY'
import hashlib
import struct
import sys

src, out, new_rd_path = sys.argv[1:4]
d = open(src, 'rb').read()
ksize, kaddr, rsize, raddr, ssize, saddr, tags, page, hver = struct.unpack_from('<IIIIIIIII', d, 8)
assert d[:8] == b'ANDROID!' and page == 4096 and hver == 2

def align(n):
    return (n + page - 1) // page * page

off = page
kern = d[off:off + ksize]
off += align(ksize)
off += align(rsize)
tail = d[off:]
new_rd = open(new_rd_path, 'rb').read()
hdr = bytearray(d[:page])
struct.pack_into('<I', hdr, 16, len(new_rd))
res = bytearray()
res += hdr
res += kern + b'\0' * (align(len(kern)) - len(kern))
res += new_rd + b'\0' * (align(len(new_rd)) - len(new_rd))
res += tail
open(out, 'wb').write(res)
print('new boot size', len(res), 'kernel', ksize, 'new ramdisk', len(new_rd), 'tail', len(tail))
print('sha256', hashlib.sha256(res).hexdigest())
open(out + '.sha256', 'w').write(hashlib.sha256(res).hexdigest() + '  boot-fnos-generic.img\n')
PY
ls -lh "$OUT"