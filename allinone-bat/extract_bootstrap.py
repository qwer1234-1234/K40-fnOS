# -*- coding: utf-8 -*-
"""Extract the bootstrap script from a built BAT for local verification.

Usage:
    python extract_bootstrap.py [path-to-bat]
"""
import base64
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
BAT = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "dist" / "K40-飞牛全套修复设置.bat"
OUT = ROOT / "_verify_extract"
OUT.mkdir(exist_ok=True)

bat = BAT.read_bytes()
marker = b":::K40-BEGIN bootstrap.ps1"
start = bat.rfind(marker)
if start < 0:
    raise SystemExit("bootstrap marker not found")
start = bat.find(b"\n", start) + 1
end = bat.find(b":::K40-END bootstrap.ps1", start)
if end < 0:
    raise SystemExit("bootstrap end marker not found")
data = base64.b64decode(bat[start:end].strip())
(OUT / "bootstrap.ps1").write_bytes(data)
print("bootstrap bytes", len(data))