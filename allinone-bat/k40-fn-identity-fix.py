#!/usr/bin/env python3
"""Make the K40 fnOS device identity unique and keep FN Connect's IDs in sync.

Why this is needed:
  * The shared flash image ships with the same /etc/device_id for every K40.
  * FN Connect binds/validates a device using trim's machine_id, which is
    derived from /etc/device_id (32 hex) + an 8 hex suffix and stored in
    /usr/trim/etc/machine_id.  If both files are not updated together, the
    pxy/trim-connect process keeps using the old run id and the cloud keeps
    sending "Got Account Unbind" / later 401 responses.

This script is idempotent:
  * An existing non-legacy unique device_id is preserved (never rotated on a
    repeated BAT run).
  * machine_id is only rewritten when it does not match the current device_id.
  * accountsrv / trim_connect are only restarted when one of the IDs changed.

Exit code 0 on success, 1 if a required service exists and fails to restart.
"""
import os
import re
import secrets
import subprocess
import sys
import time

DEVICE_ID_FILE = "/etc/device_id"
MACHINE_ID_FILE = "/usr/trim/etc/machine_id"
LEGACY_DEVICE_IDS = {"be518d480b214e8a8d101bbd85ae1fe1"}
HEX32_RE = re.compile(r"^[0-9a-fA-F]{32}$")
HEX40_RE = re.compile(r"^[0-9a-fA-F]{40}$")


def read_text(path):
    try:
        with open(path, "r", encoding="ascii", errors="ignore") as f:
            return f.read().strip()
    except FileNotFoundError:
        return ""


def chattr(path, op):
    """op is '-i' or '+i'; ignore missing chattr/filesystems without support."""
    try:
        r = subprocess.run(["chattr", op, path], stdout=subprocess.DEVNULL,
                           stderr=subprocess.DEVNULL, check=False)
        if r.returncode != 0 and op == "-i":
            print(f"WARN: chattr {op} {path} failed (continuing)")
    except FileNotFoundError:
        print("WARN: chattr not found (continuing)")


def write_file(path, value, immutable=False):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if os.path.exists(path):
        chattr(path, "-i")
    with open(path, "w", encoding="ascii", newline="\n") as f:
        f.write(value)
    os.chmod(path, 0o644)
    try:
        if hasattr(os, "chown"):
            os.chown(path, 0, 0)
    except PermissionError:
        pass
    if immutable:
        chattr(path, "+i")


def unit_exists(name):
    try:
        r = subprocess.run(["systemctl", "show", "-p", "LoadState", "--value", name],
                           stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                           text=True, check=False)
        return r.stdout.strip() == "loaded"
    except FileNotFoundError:
        return False


def restart_units(names):
    failed = []
    for name in names:
        if not unit_exists(name):
            print(f"SKIP: unit {name} not found")
            continue
        r = subprocess.run(["systemctl", "restart", name], check=False)
        if r.returncode != 0:
            failed.append(name)
    if failed:
        return failed
    time.sleep(2)
    for name in names:
        if not unit_exists(name):
            continue
        r = subprocess.run(["systemctl", "is-active", "--quiet", name], check=False)
        if r.returncode != 0:
            failed.append(name)
    return failed


def main():
    if os.geteuid() != 0:
        print("[ERROR] root privileges are required")
        return 1

    old_device = read_text(DEVICE_ID_FILE)
    device_changed = False
    if HEX32_RE.fullmatch(old_device) and old_device.lower() not in LEGACY_DEVICE_IDS:
        device_id = old_device.lower()
    else:
        device_id = secrets.token_hex(16)
        device_changed = True
        write_file(DEVICE_ID_FILE, device_id)
        print(f"[OK] /etc/device_id: {old_device or '<missing>'} -> {device_id}")

    old_machine = read_text(MACHINE_ID_FILE)
    if HEX40_RE.fullmatch(old_machine):
        suffix = old_machine[32:].lower()
    else:
        suffix = secrets.token_hex(4)
    wanted_machine = device_id + suffix
    machine_changed = False
    if old_machine.lower() != wanted_machine:
        machine_changed = True
        write_file(MACHINE_ID_FILE, wanted_machine, immutable=True)
        print(f"[OK] /usr/trim/etc/machine_id: {old_machine or '<missing>'} -> {wanted_machine}")

    if not device_changed and not machine_changed:
        print("[OK] device_id / machine_id already unique and consistent; no changes")
        return 0

    failed = restart_units(["accountsrv", "trim_connect"])
    if failed:
        print("[ERROR] failed to restart: " + ", ".join(failed))
        return 1
    print("[OK] accountsrv / trim_connect restarted with the new device identity")
    return 0


if __name__ == "__main__":
    sys.exit(main())