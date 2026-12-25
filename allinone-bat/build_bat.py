# -*- coding: utf-8 -*-
"""Build the self-extracting K40 all-in-one BAT from the files in this directory.

Usage:
    python build_bat.py [output.bat]

Default output: ./dist/K40-飞牛全套修复设置.bat
"""
import base64
import sys
from pathlib import Path

STAGE = Path(__file__).resolve().parent
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else STAGE / "dist" / "K40-飞牛全套修复设置.bat"
OUT.parent.mkdir(parents=True, exist_ok=True)

template = (STAGE / "main_template.bat").read_text(encoding="utf-8").replace("\r\n", "\n")
parts = [template.rstrip("\n") + "\n"]

names = [
    "bootstrap.ps1",
    "plink.exe",
    "prompt.ps1",
    "k40-powerkey",
    "k40-powerkey.service",
    "99-k40-powerkey.conf",
    "server.py",
    "k40-ups-policy",
    "k40-ups-policy.service",
    "Setting-k40hw.js",
    "index-D1auxRov.js",
    "k40-console-header",
    "k40-console-header.service",
    "10-k40-header.conf",
    "k40-appcenter-permfix",
    "k40-appcenter-permfix.service",
    "k40-zram-init.sh",
    "k40-zram.service",
    "k40-apn-setup.sh",
    "k40-data",
    "k40-cell-watch",
    "20-k40-shared-tmp.conf",
    "k40-fn-identity-fix.py",
    "10-k40-fast-recover.conf",
    "k40-allinone-install.sh",
]
lf_only = {
    "k40-powerkey",
    "k40-powerkey.service",
    "99-k40-powerkey.conf",
    "server.py",
    "k40-ups-policy",
    "k40-ups-policy.service",
    "Setting-k40hw.js",
    "index-D1auxRov.js",
    "k40-console-header",
    "k40-console-header.service",
    "10-k40-header.conf",
    "k40-appcenter-permfix",
    "k40-appcenter-permfix.service",
    "k40-zram-init.sh",
    "k40-zram.service",
    "k40-apn-setup.sh",
    "k40-data",
    "k40-cell-watch",
    "20-k40-shared-tmp.conf",
    "k40-fn-identity-fix.py",
    "10-k40-fast-recover.conf",
    "k40-allinone-install.sh",
}
for name in names:
    data = (STAGE / name).read_bytes()
    if name in lf_only:
        data = data.replace(b"\r\n", b"\n")
    b64 = base64.b64encode(data).decode("ascii")
    parts.append("\n:::K40-BEGIN " + name + "\n")
    for i in range(0, len(b64), 76):
        parts.append(b64[i : i + 76] + "\n")
    parts.append(":::K40-END " + name + "\n")

# Windows 中文系统默认代码页为 GBK（936），BAT 本体使用 GBK 保存，
# 避免 chcp 65001 下 set /p 读入异常。
content = "".join(parts).replace("\r\n", "\n").replace("\n", "\r\n")
OUT.write_bytes(content.encode("gbk"))
print(OUT)
print("size", OUT.stat().st_size)
print("lines", content.count("\n"))