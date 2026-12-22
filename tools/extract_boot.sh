#!/bin/bash
# Split an Android boot image into kernel/ramdisk and unpack the ramdisk.
# Usage: ./extract_boot.sh <boot.img> [outdir]
set -e
SRC_BOOT="${1:?usage: extract_boot.sh <boot.img> [outdir]}"
OUTDIR="${2:-$PWD/boot-extract}"
mkdir -p "$OUTDIR/rd-src"
cp -f "$SRC_BOOT" "$OUTDIR/boot-src.img"
python3 - "$OUTDIR" <<'PY'
import struct
import sys
outdir = sys.argv[1]
p = outdir + '/boot-src.img'
d = open(p, 'rb').read()
ksize, kaddr, rsize, raddr, ssize, saddr, tags, page, hver = struct.unpack_from('<IIIIIIIII', d, 8)
print('size', len(d), 'ksize', ksize, 'rsize', rsize, 'ssize', ssize, 'page', page, 'hver', hver)
assert d[:8] == b'ANDROID!' and page == 4096
off = page
kern = d[off:off + ksize]
off += ((ksize + page - 1) // page) * page
rd = d[off:off + rsize]
off += ((rsize + page - 1) // page) * page
print('rd magic', rd[:4])
open(outdir + '/kernel.bin', 'wb').write(kern)
open(outdir + '/ramdisk-src.bin', 'wb').write(rd)
print('tail offset', off, 'rest bytes', len(d) - off)
PY
rm -rf "$OUTDIR/rd-src"
mkdir -p "$OUTDIR/rd-src"
( cd "$OUTDIR/rd-src" && gzip -dc < "$OUTDIR/ramdisk-src.bin" | cpio -idmu --quiet )
ls -la "$OUTDIR/rd-src" | head