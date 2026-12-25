# -*- coding: utf-8 -*-
"""Verify the self-extracting BAT: markers, payload integrity and key markers.

Usage:
    python verify_bat.py [path-to-bat]
"""
import base64
import hashlib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
BAT = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "dist" / "K40-飞牛全套修复设置.bat"
b = BAT.read_bytes()
text = b.decode("gbk")
print("bat bytes", len(b), "sha256", hashlib.sha256(b).hexdigest())

names = [
    "bootstrap.ps1", "plink.exe", "prompt.ps1", "k40-powerkey",
    "k40-powerkey.service", "99-k40-powerkey.conf", "server.py",
    "k40-ups-policy", "k40-ups-policy.service", "Setting-k40hw.js",
    "index-D1auxRov.js", "k40-console-header", "k40-console-header.service",
    "10-k40-header.conf", "k40-appcenter-permfix",
    "k40-appcenter-permfix.service",
    "k40-zram-init.sh", "k40-zram.service",
    "k40-apn-setup.sh", "k40-data", "k40-cell-watch",
    "20-k40-shared-tmp.conf",
    "k40-fn-identity-fix.py",
    "10-k40-fast-recover.conf",
    "k40-allinone-install.sh",
]
assert all((":::K40-BEGIN " + n).encode("ascii") in b for n in names), "missing embedded section"
markers = {m.group(1).decode("ascii"): m.end() for m in re.finditer(rb"(?m)^:::K40-BEGIN ([^\r\n]+)\r?$", b)}
for name in names:
    begin = markers[name]
    if b[begin:begin + 2] == b"\r\n":
        begin += 2
    elif b[begin:begin + 1] == b"\n":
        begin += 1
    end = b.find((":::K40-END " + name).encode("ascii"), begin)
    data = base64.b64decode(b[begin:end].strip())
    stage = ROOT / name
    if stage.is_file():
        assert data == stage.read_bytes() or data == stage.read_bytes().replace(b"\r\n", b"\n"), (
            "payload mismatch: %s" % name
        )
    print("embedded", name, len(data), hashlib.sha256(data).hexdigest()[:16])

idx = (ROOT / "index-D1auxRov.js").read_bytes()
assert "电池与 UPS".encode("utf-8") in idx
assert b"/k40-mobile-api/ups-config" in idx
assert 'set "HOSTKEY=SHA256:' not in text, "a device host key is still hard-coded"
assert '-hostkey "%HOSTKEY%"' in text, "dynamic host key is not passed to plink"
assert not re.search(r"SHA256:[A-Za-z0-9+/]{20,}", text), "a hard-coded fingerprint is present"
assert "ssh-keyscan" in text and "HOSTKEY_FILE" in text
assert "admin1234567891011" not in text
assert "/dev/vcsa1" in (ROOT / "k40-console-header").read_text(encoding="utf-8")
assert "TTYReset=no" in (ROOT / "10-k40-header.conf").read_text(encoding="utf-8")
assert "*-tpk" in (ROOT / "k40-appcenter-permfix").read_text(encoding="utf-8")
assert "/vol1/@appshare" in (ROOT / "k40-appcenter-permfix").read_text(encoding="utf-8")
assert "PrivateTmp=false" in (ROOT / "20-k40-shared-tmp.conf").read_text(encoding="utf-8")
identity = (ROOT / "k40-fn-identity-fix.py").read_text(encoding="utf-8")
assert "be518d480b214e8a8d101bbd85ae1fe1" in identity
assert "/usr/trim/etc/machine_id" in identity
assert "K40_MODE_BAD=30" in (ROOT / "10-k40-fast-recover.conf").read_text(encoding="utf-8")
install = (ROOT / "k40-allinone-install.sh").read_text(encoding="utf-8")
assert "20-k40-shared-tmp.conf" in install and "k40-fn-identity-fix.py" in install
assert "10-k40-fast-recover.conf" in install
assert 'call :upload "10-k40-header.conf"' in text
assert 'call :upload "k40-appcenter-permfix.service"' in text
assert 'call :upload "20-k40-shared-tmp.conf"' in text
assert 'call :upload "k40-fn-identity-fix.py"' in text
assert 'call :upload "10-k40-fast-recover.conf"' in text
assert 'call :upload "k40-zram-init.sh"' in text
assert 'call :upload "k40-apn-setup.sh"' in text
assert "Broadnet" in (ROOT / "k40-apn-setup.sh").read_text(encoding="utf-8")
assert "46015" in (ROOT / "k40-data").read_text(encoding="utf-8")
assert "trim.photos" in (ROOT / "k40-appcenter-permfix").read_text(encoding="utf-8")
assert "fix_photos_tree" in (ROOT / "k40-appcenter-permfix").read_text(encoding="utf-8")
assert "Broadnet" in (ROOT / "server.py").read_text(encoding="utf-8")
assert "adsprpcd_audiopd.service" in install
assert "zstd" in (ROOT / "k40-zram-init.sh").read_text(encoding="utf-8")
assert "chromium" in install
print("OK: all checks passed (" + str(len(names)) + " sections)")