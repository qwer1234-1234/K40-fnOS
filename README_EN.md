# Redmi K40 (alioth) fnOS Port & All-in-One Patch

[![中文](https://img.shields.io/badge/README-中文-green)](README.md)

An unofficial community port of **fnOS (Feiniu NAS OS)** for **Redmi K40 / K40 5G / POCO F3 / Mi 11X (codename alioth, Snapdragon 870)**. This repository contains:

- A flashable **K40 fnOS generic package** for slot A/B (kernel, initramfs, drivers, firmware and a privacy-cleaned rootfs)
- The Windows **`K40-fnOS-allinone-fixes.bat`** all-in-one patch and its complete source code
- Privacy-cleaning and first-boot initialization scripts
- Detailed Chinese/English flashing, features, limitations and FAQ documentation

> **Status**: experimental community port, tested on fnOS 1.2.1011 / Linux 7.2.2-alioth #43. Flashing is at your own risk; back up first.
>
> **Default login**: `admin` / `admin1234567891011` — change it immediately after first login.
> **Web UI**: `http://<phone-ip>:5666` or `:5667`

---

## Documentation

| Document | Contents |
|---|---|
| [Flashing guide](docs/FLASHING_EN.md) / [中文](docs/FLASHING.md) | Partition preparation, TWRP steps, slot A/B boot, rollback |
| [Features & patches](docs/FEATURES_EN.md) / [中文](docs/FEATURES.md) | Power key, CPU/GPU/RAM display, process list fix, UPS charging/direct supply, sidebar, fixed console header, app-center permission fixer |
| [Limitations & notes](docs/LIMITATIONS_EN.md) / [中文](docs/LIMITATIONS.md) | Known limits, compatibility, privacy, power draw, upgrade notes |
| [FAQ](docs/FAQ_EN.md) / [中文](docs/FAQ.md) | Boot issues, mobile network, switching back to Android, upgrades |
| [Building from source](docs/BUILD_EN.md) / [中文](docs/BUILD.md) | BAT build, boot image build, rootfs cleaning/packing |
| [Checksums](docs/CHECKSUMS.md) | SHA256 for release assets |

---

## Releases

Prebuilt binaries are attached to **Releases**:

| Asset | Description |
|---|---|
| `K40-fnOS-flashpkg.zip.001` + `.002` | Complete flash package (split because it exceeds GitHub's 2 GiB per-asset limit) |
| `K40-fnOS-allinone-fixes.bat` | All-in-one Windows patch script |
| `SHA256SUMS.txt` | Release checksums |

**Join the split package on Windows CMD:**

```bat
copy /b K40-fnOS-flashpkg.zip.001 + K40-fnOS-flashpkg.zip.002 K40-fnOS-flashpkg.zip
```

Extract the joined ZIP and double-click `安装飞牛.bat`. Do not extract `.001` directly.

---

## Quick Start

1. **Prepare partitions manually**: unlock the bootloader and create `fnos_root` (ext4, ≥ 24 GiB recommended, 12 GiB minimum) and `fnos_vol` (for the storage pool) in TWRP/partition tools. The installer **never partitions or formats**.
2. **Boot TWRP**: enter TWRP Recovery, connect USB, and confirm `adb devices` lists the phone.
3. **Flash fnOS**: extract the joined package and run `安装飞牛.bat`. Choose slot A or B, confirm the slot twice, then type `YES`. The installer backs up the original boot image.
4. **Boot**: slot A normally boots fnOS. For slot B, power off and hold **Volume Up + Power** to boot through Recovery.
5. **Log in**: open `http://<phone-ip>:5666`, log in with `admin` / `admin1234567891011`, change the password immediately, and connect your own Wi-Fi.
6. **Create a storage pool**: use `fnos_vol` in fnOS Storage.
7. **Apply patches**: on a Windows PC in the same LAN, run `K40-fnOS-allinone-fixes.bat`, enter the K40 IP, username (default `admin`) and password. The script connects over SSH, elevates with `sudo`, and installs everything.

See [Flashing guide](docs/FLASHING_EN.md) for details.

---

## Feature Summary

### Flash package / Linux support

- **Linux 7.2.2-alioth #43** kernel + generic initramfs: finds root by GPT `PARTLABEL=fnos_root`, no hard-coded device node.
- **GPU**: Adreno 650/GMU firmware and Venus V4L2 hardware video encode/decode (`venus-core/dec/enc`).
- **Wireless**: ath11k/QCA6390 Wi-Fi, Bluetooth firmware and drivers.
- **Cellular**: SDX55M firmware, MHI/ESOC/rmtfs/mhi_wwan, ModemManager integration, 4G/5G self-healing scripts.
- **Other**: audio/speakers, display/touch, battery/fast charging, USB networking, SSH, USB OTG, fnOS lockless md bitmap compatibility, Photos write-permission fix.
- **Privacy cleaning**: no original Wi-Fi password, SSH keys, IMEI/EFS/calibration, Photos DB, logs or personal files. On first boot, `/var/lib/rmtfs` is populated from the **phone's own modem partitions**, and SSH host keys and machine-id are regenerated.

### All-in-one BAT patches

| Feature | Description |
|---|---|
| Power key | Single click toggles screen on/off; hold ≥ 3 s to shut down; auto screen-off after 5 min with screen on |
| Hardware info | Proper CPU/GPU model, architecture and core counts; RAM type/speed/size |
| Resource manager | Fixes empty process/service lists (`resmon_service` patch) |
| UPS charging | Adds charge lower/upper limits under Settings → Power & Hardware → UPS |
| Low-battery shutdown | Adds percentage input for “until battery low”; shows notification “电量低于设定值，将于2min后自动关机” and shuts down after 2 minutes |
| USB direct supply | After reaching the charge limit, enables direct supply mode; threshold shares the charge upper limit so the battery barely charges/discharges |
| Right sidebar | Adds a battery card showing charge, UPS rule and power connection; resizes cards for readability |
| Fixed console header | Keeps fnOS logo, hostname, login IP and Web UI address pinned at the top of tty1 while kernel/system logs scroll below |
| App-center permission fixer | Automatically restores missing execute bits on `/vol1/appcenter-downloads/*-tpk` and DDNS-GO directories, fixing `permission denied` / “script failed for unknown reason” when installing DDNS-GO and similar apps |

### Fixed console header details

- Installs `/usr/local/bin/k40-console-header`, `k40-console-header.service` and a `getty@tty1` drop-in `10-k40-header.conf` (`TTYReset=no`, `TTYVHangup=no`, `TTYVTDisallocate=no`).
- Adds `-i` to the `agetty` invocation in `getty@tty1`'s `override.conf` when missing, so the login prompt no longer clears the screen; the original file is backed up under `/var/backups/k40-allinone/<timestamp>/`.
- Parses `/etc/issue` for the logo, OS version, hostname, IPv4 addresses and Web UI port, and refreshes automatically when the IP changes.
- Reserves about 14 fixed lines at the top and uses a terminal scroll region (DECSTBM) so logs scroll below.

### App-center permission fixer details

- Installs `/usr/local/bin/k40-appcenter-permfix` and `k40-appcenter-permfix.service` (enabled at boot).
- Uses inotify plus a periodic fallback scan on `/vol1/appcenter-downloads/*-tpk` and the DDNS-GO directories under `@appcenter/@appdata/@appmeta`; adds missing `x` bits (`755`) and makes `server/ddns-go-*` executable.
- Only adds permission bits when missing; ownership and user data are not modified. Useful for app packages that declare `run-as: package`.
- Inspect with `systemctl status k40-appcenter-permfix.service` and `journalctl -u k40-appcenter-permfix -n 50`.

See [Features & patches](docs/FEATURES_EN.md).

---

## Important Notes

- Only for **alioth** (Redmi K40 / K40 5G / POCO F3 / Mi 11X).
- Partitions must be created **manually**; `fnos_vol` is never formatted by the installer.
- The default password is public in these docs — **change it immediately**.
- fnOS major updates may overwrite frontend/service/`getty@tty1` configuration; **re-run the BAT** after upgrading to restore all patches.
- The app-center permission fixer watches the `/vol1` volume by default; adapt the paths in the script if your storage pool is mounted elsewhere.
- For always-plugged NAS use, watch thermals and battery safety. Measured idle USB-input power was about 2.0–2.4 W in the test setup; this is not a guarantee.
- Unofficial community project, not affiliated with Xiaomi or fnOS.

Full details: [Limitations & notes](docs/LIMITATIONS_EN.md), [FAQ](docs/FAQ_EN.md).

---

## Repository Layout

```text
.
├── flash-package/              # Installer scripts and device scripts (large payloads in Releases)
├── allinone-bat/               # All-in-one BAT source and build/verify scripts
├── rootfs-overlay/             # First-boot rootfs initialization files
├── tools/                      # Boot/initramfs build and rootfs staging scripts
└── docs/                       # Chinese/English documentation
```

---

## Build from Source

```bash
cd allinone-bat
python build_bat.py
python verify_bat.py
```

Output: `allinone-bat/dist/K40-飞牛全套修复设置.bat` (the Release asset name is ASCII: `K40-fnOS-allinone-fixes.bat`). See [Building from source](docs/BUILD_EN.md) for boot image and rootfs packaging.

---

## Credits & Disclaimer

- Thanks to fnOS for the base system and to the community SM8250/alioth mainline and kernel porting work.
- `plink.exe` is from PuTTY 0.85 and remains under its original license; it is only used to upload patches over SSH on Windows.
- No commercial license is granted. Flashing and modifying system partitions can brick the device, erase data or lose modem calibration. Use at your own risk.