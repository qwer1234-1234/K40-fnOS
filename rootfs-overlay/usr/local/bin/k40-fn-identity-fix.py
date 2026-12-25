#!/usr/bin/env python3
"""Make the K40 fnOS device identity unique on first boot and keep FN Connect IDs in sync.

The flash image ships with a shared placeholder /etc/device_id and
/usr/trim/etc/machine_id.  On first boot this script replaces them with a
random per-device identity, updates trim-sac capability registration to the
new /etc/machine-id, and (if accountsrv / trim_connect already started)
restarts them so FN Connect uses the new run id.

It is idempotent: an existing non-legacy device_id is preserved.
"""
import glob
import os
import re
import secrets
import subprocess
import sys
import time

DEVICE_ID_FILE = "/etc/device_id"
MACHINE_ID_FILE = "/usr/trim/etc/machine_id"
SYS_MACHINE_ID_FILE = "/etc/machine-id"
CAPABILITY_GLOBS = [
    "/etc/trim/trim-sac/push/capabilities/*.json",
    "/usr/trim/config/trim-sac/push/capabilities/*.json",
]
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


def write_file(path, value, mode=0o644, immutable=False, uid=0, gid=0):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if os.path.exists(path):
        chattr(path, "-i")
    with open(path, "w", encoding="ascii", newline="\n") as f:
        f.write(value)
    os.chmod(path, mode)
    try:
        if hasattr(os, "chown"):
            os.chown(path, uid, gid)
    except PermissionError:
        pass
    if immutable:
        chattr(path, "+i")


def ensure_system_machine_id():
    cur = read_text(SYS_MACHINE_ID_FILE)
    if HEX32_RE.fullmatch(cur):
        return cur.lower()
    try:
        subprocess.run(["systemd-machine-id-setup"], check=False,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except FileNotFoundError:
        pass
    cur = read_text(SYS_MACHINE_ID_FILE)
    if HEX32_RE.fullmatch(cur):
        return cur.lower()
    new_id = secrets.token_hex(16)
    write_file(SYS_MACHINE_ID_FILE, new_id + "\n")
    try:
        os.makedirs("/var/lib/dbus", exist_ok=True)
        dbus_path = "/var/lib/dbus/machine-id"
        if os.path.islink(dbus_path) or not os.path.exists(dbus_path):
            os.symlink("/etc/machine-id", dbus_path)
        else:
            write_file(dbus_path, new_id + "\n")
    except OSError as exc:
        print(f"WARN: dbus machine-id update failed: {exc}")
    return new_id


def update_capabilities(machine_id):
    changed = 0
    for pattern in CAPABILITY_GLOBS:
        for path in glob.glob(pattern):
            try:
                with open(path, "r", encoding="utf-8", errors="ignore") as f:
                    text = f.read()
                new_text = re.sub(r'("machineId"\s*:\s*")[0-9a-fA-F-]{16,}(")',
                                  r'\g<1>' + machine_id + r'\g<2>', text)
                if new_text != text:
                    st = os.stat(path)
                    with open(path, "w", encoding="utf-8", newline="\n") as f:
                        f.write(new_text)
                    os.chmod(path, st.st_mode & 0o777)
                    changed += 1
            except OSError as exc:
                print(f"WARN: capability update {path} failed: {exc}")
    if changed:
        print(f"[OK] refreshed machineId in {changed} trim-sac capability file(s)")


def unit_loaded(name):
    try:
        r = subprocess.run(["systemctl", "show", "-p", "LoadState", "--value", name],
                           stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                           text=True, check=False)
        return r.stdout.strip() == "loaded"
    except FileNotFoundError:
        return False


def unit_active(name):
    try:
        return subprocess.run(["systemctl", "is-active", "--quiet", name],
                              check=False).returncode == 0
    except FileNotFoundError:
        return False


def restart_active_units(names):
    failed = []
    restarted = []
    for name in names:
        if not unit_loaded(name):
            print(f"SKIP: unit {name} not found")
            continue
        if not unit_active(name):
            print(f"SKIP: unit {name} not active yet; it will start with the new identity")
            continue
        r = subprocess.run(["systemctl", "restart", name], check=False)
        if r.returncode != 0:
            failed.append(name)
        else:
            restarted.append(name)
    if restarted:
        time.sleep(2)
        for name in restarted:
            if not unit_active(name):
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
    if (not device_changed and HEX40_RE.fullmatch(old_machine)
            and old_machine[:32].lower() == device_id):
        suffix = old_machine[32:].lower()
    else:
        suffix = secrets.token_hex(4)
    wanted_machine = device_id + suffix
    machine_changed = False
    if old_machine.lower() != wanted_machine:
        machine_changed = True
        write_file(MACHINE_ID_FILE, wanted_machine, immutable=True)
        print(f"[OK] /usr/trim/etc/machine_id: {old_machine or '<missing>'} -> {wanted_machine}")

    sys_machine_id = ensure_system_machine_id()
    update_capabilities(sys_machine_id)

    failed = restart_active_units(["accountsrv", "trim_connect"])
    if failed:
        print("[ERROR] failed to restart: " + ", ".join(failed))
        return 1
    if device_changed or machine_changed:
        print("[OK] device identity initialized")
    else:
        print("[OK] device_id / machine_id already unique and consistent; no changes")
    return 0


if __name__ == "__main__":
    sys.exit(main())