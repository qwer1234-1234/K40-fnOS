> **Release asset names are ASCII** (`K40-fnOS-flashpkg.zip.001/.002`, `K40-fnOS-allinone-fixes.bat`) because GitHub strips non-ASCII characters from release asset names. Local build outputs use the Chinese names shown below.

# Building from Source

This page explains how to rebuild the BAT, boot image and flash package from this repository.

---

## 1. Requirements

- Windows 10/11 (to build/run the BAT; includes `ssh-keyscan`/`ssh-keygen`)
- Python 3
- Linux or WSL Ubuntu (for ext4/rootfs handling and tar)
- For flashing: TWRP, ADB drivers and a K40 with partitions prepared

---

## 2. Build the All-in-One BAT

`allinone-bat/` contains all runtime files embedded into the self-extracting BAT:

| File | Purpose |
|---|---|
| `main_template.bat` | Main flow: IP/username/password prompts, host fingerprint, upload, sudo install, cleanup |
| `bootstrap.ps1` / `prompt.ps1` | Self-extraction and hidden password input |
| `plink.exe` | PuTTY 0.85 for SSH upload |
| `k40-powerkey`, `.service`, `99-k40-powerkey.conf` | Power key & auto screen-off |
| `Setting-k40hw.js`, `index-D1auxRov.js` | Hardware display, UPS page and sidebar frontend patches |
| `server.py`, `k40-ups-policy`, `.service` | UPS/charge/direct-supply backend policy |
| `k40-console-header`, `.service`, `10-k40-header.conf` | Fixed console header (logo/IP) and scrolling logs |
| `k40-appcenter-permfix`, `.service` | App-center `*-tpk` and DDNS-GO directory permission fixer |
| `k40-allinone-install.sh` | On-device installer |

Build:

```bash
cd allinone-bat
python build_bat.py
python verify_bat.py
```

Output: `allinone-bat/dist/K40-飞牛全套修复设置.bat`

`build_bat.py` encodes the BAT as GBK for Chinese Windows CMD and checks embedded segments against source files. `verify_bat.py` checks all 17 segments, verifies no old device host key is hard-coded, confirms dynamic `ssh-keyscan`/`HOSTKEY_FILE` logic, checks UPS hooks in `index-D1auxRov.js`, and verifies the console header script, `10-k40-header.conf` and `*-tpk` permission fixer are embedded and uploaded.

Custom output path:

```bash
python build_bat.py /path/to/output.bat
```

---

## 3. Build boot-fnos-generic.img

Scripts under `tools/`:

- `extract_boot.sh <boot.img> [outdir]`: split an Android boot image and unpack ramdisk.
- `init_fnos_generic.sh`: generic fnOS initramfs init.
- `build_boot_generic.sh`: replace ramdisk and repack the boot image.
- `stage1_rootfs.sh`: rootfs skeleton and `k40-assemble-md` script (reference).

Example:

```bash
RD_SRC=/path/to/ramdisk-dir SRC_BOOT=/path/to/source-boot.img \
  ./tools/build_boot_generic.sh payload/boot-fnos-generic.img
```

---

## 4. Privacy Cleaning & Repacking rootfs

Start from an unpacked fnOS rootfs (e.g. `/opt/k40-rootfs-clean`). Before publishing:

1. Apply `tools/stage1_rootfs.sh` and the first-boot overlay in `rootfs-overlay/`:
   - `usr/local/bin/k40-rmtfs-seed.sh`
   - `etc/systemd/system/k40-rmtfs-seed.service`
   - `etc/systemd/system/k40-ssh-keygen.service`
2. Remove build-device data (categories):
   - personal Wi-Fi profiles and connection timestamps under `/etc/NetworkManager/system-connections/`;
   - leases, seen-bssids, timestamps, secret_key and state under `/var/lib/NetworkManager/`;
   - `/root/.ssh/authorized_keys`, `/root/.viminfo`, `/root/.lesshst`, `/root/.docker/` and build backups;
   - `/var/lib/rmtfs/*.bin` and `/var/lib/mhi-efs/*` (IMEI/EFS/RF calibration);
   - old SSH host keys `/etc/ssh/ssh_host_*`;
   - old `/etc/machine-id`, `/var/lib/dbus/machine-id`, and old machineId values in `etc/trim/trim-sac/push/capabilities/*.json`;
   - `etc/trim/trim.lic` (old license) and old fnOS connect certificate;
   - Photos DB, event logs, qBittorrent config, Samba TDB, upower history, PostgreSQL backup CSVs/logs;
   - old WebDAV links under `/share/home/1000/webdav` and runtime state such as `/var/lib/k40/last-seen`.
3. Create `/home/admin` matching the uid/gid in `/etc/passwd`, keeping the public default password.
4. Repack without xattrs for busybox tar compatibility:

```bash
cd /opt/k40-rootfs-clean
tar --no-xattrs --no-acls --numeric-owner -czpf \
  /path/to/payload/fnos-rootfs.tar.gz .
```

5. Update `payload/checksums.sha256`:

```text
<sha256>  fnos-rootfs.tar.gz
<sha256>  boot-fnos-generic.img
```

> Never commit or publish `nv_fsg.img`, `nv_mdm1m9kefs*.img`, EFS backups, real IPs, Wi-Fi passwords or SSH private keys.

---

## 5. Assemble the Flash ZIP

`flash-package/` should contain:

```text
安装飞牛.bat
安装飞牛.ps1
刷机说明.md
payload/
  boot-fnos-generic.img
  fnos-rootfs.tar.gz
  checksums.sha256
tools/
  adb.exe
  AdbWinApi.dll
  AdbWinUsbApi.dll
  arm64/
    busybox
    precheck.sh
    restore_rootfs.sh
    write_boot.sh
```

Create `K40-fnOS-flashpkg.zip`. Since it exceeds GitHub's 2 GiB asset limit, split on Linux:

```bash
split -b 1900M K40-fnOS-flashpkg.zip K40-fnOS-flashpkg.zip.part-
mv K40-fnOS-flashpkg.zip.part-aa K40-fnOS-flashpkg.zip.001
mv K40-fnOS-flashpkg.zip.part-ab K40-fnOS-flashpkg.zip.002
```

Users join on Windows:

```bat
copy /b K40-fnOS-flashpkg.zip.001 + K40-fnOS-flashpkg.zip.002 K40-fnOS-flashpkg.zip
```

Finally record SHA256 values in `docs/CHECKSUMS.md` and the Release `SHA256SUMS.txt`.