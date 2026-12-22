# Redmi K40 (alioth) fnOS Port & All-in-One Patch

[![中文](https://img.shields.io/badge/README-中文-green)](README.md)
![Device](https://img.shields.io/badge/Device-Redmi%20K40%20%2F%20alioth-e1000e)
![SoC](https://img.shields.io/badge/SoC-Snapdragon%20870-ff6900)
![Kernel](https://img.shields.io/badge/Kernel-Linux%207.2.2--alioth-1f6feb)
![fnOS](https://img.shields.io/badge/fnOS-1.2.1011-00a870)
![Status](https://img.shields.io/badge/Status-Experimental-orange)
![License](https://img.shields.io/badge/License-Community%20Project-lightgrey)

An unofficial community port of **fnOS (Feiniu NAS OS)** for **Redmi K40 / K40 5G / POCO F3 / Mi 11X (codename alioth, Snapdragon 870)**. The goal is to turn a spare phone into a compact always-on NAS with Web administration, storage pools, hardware transcoding, cellular connectivity, UPS battery policy and full power-key control.

This repository provides both ready-to-flash binaries and the complete installer, patch sources, first-boot initialization scripts, privacy-cleaning workflow and bilingual documentation for reproduction, review and further development.

> **Status**: experimental community port, verified on fnOS **1.2.1011** + **Linux 7.2.2-alioth #43**. Flashing erases `fnos_root` and overwrites the target slot's `boot`; back up first and proceed at your own risk.

---

## Original Login Credentials & First-Time Use (Important)

The package boots as a **freshly initialized system**. It does not keep the previous system account, Wi-Fi, SSH keys or personal data. Use the public default credentials below after the first flash:

| Item | Default value |
|---|---|
| Username | `admin` |
| Login password | `admin1234567891011` |
| SSH account | `admin` / `admin1234567891011` (same password as Web) |
| Web UI | `http://<phone-ip>:5666` or `http://<phone-ip>:5667` |
| USB network | `usb0` fixed at `172.16.42.1/24` |
| SSH port | `22` |

**Do these immediately after the first login:**

1. Change the Web administrator password and the SSH password (they are identical by default);
2. Connect your own Wi-Fi in fnOS network settings (the image carries no previous Wi-Fi credentials);
3. Create a storage pool on `fnos_vol` under **Storage**;
4. If fnOS asks for activation/login, follow the on-screen instructions;
5. Never commit your new password, SSH private keys or EFS/modem backups to a public repository or share them with others.

> The default password is public in these docs and is only meant for initial installation and debugging. Change it before exposing the device to the Internet or an untrusted LAN, and restrict access to ports 22 / 5666 / 5667.

---

## Overview

The Redmi K40 packs a Snapdragon 870 (SM8250), Adreno 650 GPU, QCA6390 Wi-Fi, SDX55M 5G modem and UFS 3.1 storage — a good fit for a lightweight NAS. This project combines a mainline Linux kernel, device tree, drivers/firmware and an fnOS rootfs into a phone-compatible system, then adds the capabilities a desktop NAS expects but a phone lacks:

- Locates the system disk and storage pool by GPT partition labels instead of hard-coded device nodes;
- Provides Adreno 650/GMU, Venus V4L2 hardware encode/decode, ath11k Wi-Fi/Bluetooth, SDX55M modem, audio/touch/fast-charging drivers;
- Adapts the fnOS Web UI, Settings, Resource Manager and right sidebar to the K40, fixing CPU/GPU/RAM display, empty process lists and Settings crashes;
- Adds UPS charge limits, low-battery notification with a 2-minute shutdown countdown and USB direct-supply mode for the internal battery;
- Installs everything from one Windows BAT over SSH with sudo, automatic backups and safe re-runs after upgrades.

The image carries **no personal data from the original phone**: Wi-Fi profiles, SSH keys, IMEI/EFS backups, machine-id, Photos databases, logs and personal files are removed. On first boot, `rmtfs` data is rebuilt from the phone's **own** modem partitions and fresh SSH host keys are generated.

---

## Community Articles & Videos

| Type | Content |
|---|---|
| Coolapk post | [Redmi K40 fnOS installation share](https://www.coolapk.com/feed/75729921?s=NmUxMWQ5NDUxMTIyM2RiZzZiMmE2M2Izega1673) |
| Bilibili video | [Redmi K40: native fnOS ARM version, non-VM — flash package in the video description](https://b23.tv/C9zsh3F) |

> These are third-party community posts; their descriptions and download links may change over time. For the flash package, fix scripts and checksums, always refer to this repository's Releases and documentation.

---

## Supported Device & Environment

| Item | Requirement / Verified value |
|---|---|
| Model | Redmi K40 / K40 5G / POCO F3 / Mi 11X (codename **alioth**) |
| SoC | Snapdragon 870 (SM8250), Adreno 650 |
| Bootloader | Unlocked; TWRP Recovery and ADB available |
| fnOS version | **1.2.1011** (other versions may need frontend patch adaptation) |
| Kernel | **Linux 7.2.2-alioth #43** |
| Partitions | `fnos_root` (ext4, 12 GiB minimum, ≥ 24 GiB recommended) + `fnos_vol` (storage pool, preferably blank/unformatted) |
| Flashing PC | Windows 10/11 with ADB drivers and built-in OpenSSH |
| Patch installation | Windows PC on the same LAN as the K40, able to reach port 22 |

> For **alioth only**. Do not flash other models. Screen, touch or RF calibration may vary slightly between batches.

---

## Release Assets & Verification

Prebuilt binaries are published on [Releases v1.0.0](https://github.com/qwer1234-1234/K40-fnOS/releases/tag/v1.0.0):

| Asset | Size | Purpose |
|---|---:|---|
| `K40-fnOS-flashpkg.zip.001` | 1,992,294,400 B (~1.86 GiB) | Flash package part 1 |
| `K40-fnOS-flashpkg.zip.002` | 297,089,712 B (~283 MiB) | Flash package part 2 |
| `K40-fnOS-allinone-fixes.bat` | 7,234,624 B (~6.9 MiB) | All-in-one Windows patch script |
| `SHA256SUMS.txt` | Release checksum list | Verify downloads |

**Join the split package on Windows CMD:**

```bat
copy /b K40-fnOS-flashpkg.zip.001 + K40-fnOS-flashpkg.zip.002 K40-fnOS-flashpkg.zip
```

The joined ZIP is about 2,289,384,112 B (2.13 GiB). It contains `安装飞牛.bat`, `安装飞牛.ps1`, `payload/fnos-rootfs.tar.gz`, `payload/boot-fnos-generic.img`, `payload/checksums.sha256` and `tools/` with adb, busybox and partition/restore scripts. **Do not extract `.001` directly.**

See [docs/CHECKSUMS.md](docs/CHECKSUMS.md) for SHA256 values, or run `certutil -hashfile <file> SHA256` on Windows.

---

## Before Flashing

### 1. Prepare partitions manually

This is **approach 1**: the installer only writes `fnos_root` and `boot_a`/`boot_b`. It **never partitions, resizes or formats `fnos_vol`**. Unlock the bootloader and create the following in TWRP or a partition tool:

| GPT partition name (PARTLABEL) | Size | Filesystem | Purpose |
|---|---:|---|---|
| `fnos_root` | 12 GiB min, ≥ 24 GiB recommended | **ext4** | fnOS system disk (contents erased during install) |
| `fnos_vol` | As needed, e.g. ≥ 16 GiB | Preferably blank/unformatted | Storage pool created inside fnOS |

Partition names must exactly match `PARTLABEL`; `fnos_root` must already be ext4. The installer will not format it. Back up important data first and connect only one phone at a time.

### 2. Pre-flash checklist

- [ ] All data you want to keep is backed up (the installer does not back up old `fnos_root` contents);
- [ ] `fnos_root` (ext4, ≥ 12 GiB) and `fnos_vol` are ready;
- [ ] The PC has ADB drivers and can see the phone in TWRP;
- [ ] `.001` + `.002` join and extract cleanly and checksums match;
- [ ] Phone battery ≥ 50% and the USB cable is stable;
- [ ] Mi Account / Find Device features that could affect boot are signed out;
- [ ] You know the target slot (A/B) and keep the other slot as an Android fallback.

---

## Quick Start

### 1. Flash fnOS

1. Power off the phone, boot into **TWRP Recovery**, connect USB and verify `adb devices` lists it.
2. Extract the joined `K40-fnOS-flashpkg.zip` and double-click `安装飞牛.bat`.
3. Confirm the prompts. The script verifies payload SHA256, ADB connection, `alioth` model, and that `fnos_root` is ext4 with ≥ 12 GiB.
4. Choose slot **A** or **B** and confirm the same slot again.
5. Type uppercase **`YES`** to confirm writing.
6. The original boot image is backed up to `backup\<timestamp>\boot_A.before.img` or `boot_B.before.img` with partition info. The ~2.1 GiB `fnos-rootfs.tar.gz` is then streamed to `fnos_root`, followed by `boot-fnos-generic.img`.
7. Reboot when done. **Do not unplug USB while the rootfs is transferring.**

### 2. Boot and initialize

- **Slot A**: normally boots fnOS; if it still boots Android, check the active slot.
- **Slot B**: normal power-on may not load slot B. Power off and hold **Volume Up + Power** to boot through Recovery. Use the same combo if it stops at fastboot.
- First boot takes ~30 seconds to several minutes while SSH host keys, rmtfs data and service state are initialized.
- Open `http://<phone-ip>:5666`, log in as `admin` / `admin1234567891011`, change the password immediately and connect your own Wi-Fi.
- In fnOS **Storage**, create a pool on `fnos_vol`; `k40-assemble-md.service` will then assemble the md array by `PARTLABEL=fnos_vol`.

### 3. Install the all-in-one patch

On a Windows PC, run `K40-fnOS-allinone-fixes.bat`:

1. Enter the K40's LAN IP (e.g. `192.168.0.39`);
2. Enter the username (press Enter for `admin`);
3. Enter the password without echo;
4. The script dynamically fetches the SSH host-key fingerprint, connects with `plink.exe`, uploads components, and elevates via `sudo -S`;
5. Services are restarted and status is printed.

Installed features:

- Power key: single click toggles screen, hold ≥ 3 s powers off, auto screen-off after 5 minutes;
- CPU/GPU model, architecture, core counts, and RAM size/type/speed;
- Resource Manager process/service list fix;
- UPS charge lower/upper limits, low-battery percentage notification and 2-minute auto shutdown;
- USB direct-supply mode (threshold tied to the charge upper limit);
- Right sidebar battery/UPS/power-source card and card-size tuning.

> Re-running a newer BAT over an older version is safe: files are backed up first, and the already-patched `resmon_service` is skipped.

See [Flashing guide](docs/FLASHING_EN.md) and [Features & patches](docs/FEATURES_EN.md).

---

## Feature Details

### 1. Base system & Linux support

| Module | Details |
|---|---|
| Kernel & boot | Linux 7.2.2-alioth #43; generic initramfs finds root by GPT `PARTLABEL=fnos_root`, hides the second Android UFS LUN, keeps USB NCM/ACM rescue shell |
| GPU / video | Adreno 650/GMU firmware; Venus V4L2 hardware encode/decode (`venus-core/dec/enc`) |
| Wireless | ath11k/QCA6390 Wi-Fi and Bluetooth firmware/drivers |
| Cellular | SDX55M firmware; MHI/ESOC/rmtfs/mhi_wwan; ModemManager integration; 5G→4G self-healing scripts |
| Storage | fnOS lockless md bitmap compatibility (`md-mod.ko`) fixes 126-second pool creation/wait; `k40-assemble-md.service` assembles arrays automatically |
| Other | Audio/speakers, display/touch, battery/fast charging, USB networking, SSH, USB OTG, Photos write-permission fix |
| Privacy cleanup | Removes old Wi-Fi profiles, SSH authorized_keys/host keys, IMEI/EFS/calibration, old machine-id, Photos DB, logs/cache, old backups and personal files |
| First-boot fill-in | `k40-rmtfs-seed.service` populates `/var/lib/rmtfs` from the phone's **own** `modemst1/modemst2/fsg/fsc/mdm1m9kefs1/2/3`; `k40-ssh-keygen.service` generates new SSH host keys |

### 2. Power key

Files: `/usr/local/bin/k40-powerkey`, `k40-powerkey.service`, `/etc/systemd/logind.conf.d/99-k40-powerkey.conf`.

| Action | Behavior |
|---|---|
| Short press (≥ 30 ms) | Toggle screen on/off |
| Hold ≥ 3 seconds | Graceful system poweroff |
| Screen stays on for 5 minutes | Auto screen-off (`K40_SCREEN_TIMEOUT=300` default) |

Managed by systemd with boot autostart; the installer reloads logind and avoids conflicts with the default power-key handling. Re-run the BAT if an fnOS upgrade overwrites the logind configuration.

### 3. CPU / GPU / RAM display

- CPU model, architecture, core/thread information;
- GPU model, architecture and core count;
- RAM capacity, type, frequency and related specs;
- Frontend file: `Setting-k40hw.js` → `/usr/trim/www/assets/Setting-k40hw.js`;
- Served through nginx `location ^~ /k40-assets/` with caching disabled to avoid stale assets; patches `index-D1auxRov.js`, `preload-helper-DgFuoWHe.js` and `index.html`.
- Verified on fnOS 1.2.1011; major upgrades may change asset hashes and require updated patches and a BAT re-run.

### 4. Resource Manager process/service list fix

On the K40 kernel, `/proc/<pid>/io` is unavailable, so fnOS `resmon_service` throws while reading process IO and the process/service lists appear empty. The patch changes `ParseProcIOSpeed` at offset `0x105ae0` to return 0:

```asm
mov w0, #0
ret
```

The script verifies the original bytes: already patched is skipped; unexpected bytes abort without touching the file. After patching, lists work; a `0` or `-` in the disk-I/O column is a kernel limitation, not a patch failure.

### 5. UPS charge limits & low-battery protection

Location: fnOS → **Settings → Power & Hardware → UPS**. Config lives in `/var/lib/k40/ups-policy.json`; defaults:

```json
{
  "chargeMin": 20,
  "chargeMax": 100,
  "lowBattPercent": 20,
  "upsEnabled": false,
  "shutdownPolicyType": "LOWBATT",
  "shutdownPolicyOnBattValue": 1,
  "usbDirectSupply": false
}
```

**Charge lower/upper limits:**

- Charger online and battery ≥ `chargeMax`: stop charging (`constant_charge_current_max` set to 0, or enter USB direct supply);
- After charging stops, battery ≤ `chargeMin`: restore charging current;
- `chargeMax=100` without USB direct supply: treated as unlimited;
- The daemon keeps correcting charging current if the driver restores it after cable/charger events;
- Keep `chargeMin < chargeMax`. Equal values have no hysteresis and may toggle rapidly near the threshold. `79% / 80%` works but toggles more often.

**Low-battery notification & auto shutdown:**

When `upsEnabled=true` and `shutdownPolicyType=LOWBATT`:

1. Battery below `lowBattPercent` while not charging;
2. System notification: **“电量低于设定值，将于2min后自动关机”**;
3. Starts a 120-second countdown;
4. If power returns or battery rises during the countdown, sends “已恢复供电，已取消自动关机” and cancels shutdown;
5. Otherwise runs `systemctl poweroff` (fallback `/sbin/shutdown -h now`).

**USB direct supply:**

- With `usbDirectSupply=true`, `chargeMax` is also the direct-supply threshold;
- When the charger is connected and battery reaches `chargeMax`, enters direct supply: limits charge current to 500 mA and dynamically adjusts input current limit ICL (200 mA–3 A, 50 mA steps, EMA smoothing) to keep battery current near zero;
- Adjusts ICL when battery current exceeds a ±30 mA deadband, reducing repeated charge/discharge;
- Exits and restores charging parameters when the charger is unplugged, the switch is turned off, `chargeMax` changes, or battery falls to `≤ chargeMin`;
- Software estimation only: small charge/discharge still occurs with load changes; not a hardware bypass supply;
- Changing `chargeMax` also changes the direct-supply threshold; the UI prevents conflicting settings.

### 6. Right sidebar

- New battery card: current charge, UPS policy and power source (charger/battery);
- Runtime card slightly enlarged with more spacing between CPU/RAM/GPU rings;
- Storage I/O card slightly reduced;
- Data comes from `server.py` endpoint `/k40-mobile-api/ups-config` and system interfaces.

---

## Usage Notes & Cautions

### First boot & accounts

- **Change passwords before regular use**: the default `admin1234567891011` is public. Change it immediately and do not port-forward 5666/5667/22 to the Internet.
- **Do not share the default password**: create separate accounts if multiple people use the LAN, and disable SSH access you do not need.
- **First boot is slower**: SSH key generation, modem data initialization and service-state rebuild can take 30 seconds to minutes. Do not cut power repeatedly.
- **Old Wi-Fi is not migrated**: join your Wi-Fi inside fnOS, or connect a PC directly via USB NIC `172.16.42.1` as a rescue path.
- **Activation prompt**: after removing old authorization and resetting machine-id, fnOS may ask to activate/log in on first boot; follow the on-screen instructions.

### Daily use

- **Always-plugged NAS**: set a charge upper limit (e.g. 60%–80%) and enable USB direct supply to reduce full-charge stress and cycling; still watch heat and battery swelling.
- **Thermals & load**: the phone has no active cooling. GPU transcoding, heavy I/O and fast downloads heat it up and cause throttling. Keep it ventilated and never cover it with bedding or pillows.
- **Storage pool**: `fnos_vol` is not formatted by the installer. Creating a pool erases that partition — double-check the selection.
- **USB OTG**: keyboards, mice and flash drives work; use a powered hub for bus-powered HDDs. Using OTG while charging can hit USB role/power limits.
- **Cellular**: MHI enumeration takes 20–90 seconds; 5G registration may fail in some areas and fall back to LTE. Default APNs are `cmnet`/`ctnet`/`3gnet`; special SIMs may need manual APN setup.
- **System upgrade**: clicking upgrade inside fnOS may overwrite frontend assets, nginx config and base services, making CPU/GPU display, sidebar, UPS and process fixes disappear. Back up before upgrading, re-run the BAT after upgrading; if asset hashes changed, patches may need updating or rootfs may need reflashing.
- **Power & reboot**: avoid cutting power as a normal shutdown. Use the fnOS shutdown, hold the power key ≥ 3 s, or run `poweroff`. Plugging the charger back in during the low-battery countdown cancels shutdown.
- **Backups**: do not keep important data on a single phone disk only; back up to a PC or another NAS regularly. Flashing and system partition changes carry data-loss risk.

### Security & privacy

- The image removes old Wi-Fi passwords, SSH keys, IMEI/EFS/calibration, Photos DB, logs and backups; first boot rebuilds rmtfs from the **phone's own** modem partitions.
- Never share your `modemst`/EFS backups, IMEI, Wi-Fi password, SSH private keys, `/var/lib/rmtfs` or `/var/backups`.
- Default USB NIC `usb0` is `172.16.42.1/24`; on public networks change default passwords and limit SSH exposure.
- fnOS upgrades overwrite patches; after re-running the BAT, re-check password and SSH settings were not reset.

---

## Install, Backup & Rollback

### Key files on the device

| Path | Purpose |
|---|---|
| `/usr/local/bin/k40-powerkey` | Power-key daemon |
| `/etc/systemd/system/k40-powerkey.service` | Power-key service |
| `/etc/systemd/logind.conf.d/99-k40-powerkey.conf` | logind power-key config |
| `/usr/trim/www/assets/Setting-k40hw.js` | CPU/GPU/RAM display patch |
| `/usr/trim/www/assets/index-D1auxRov.js` | Frontend & battery sidebar patch |
| `/usr/trim/www/assets/preload-helper-DgFuoWHe.js` | Preload path patch |
| `/usr/trim/bin/resmon_service` | Patched process-list service |
| `/usr/local/share/k40-mobile/server.py` | UPS status API service |
| `/usr/local/bin/k40-ups-policy` | Charge/UPS/direct-supply daemon |
| `/etc/systemd/system/k40-ups-policy.service` | Policy service |
| `/var/lib/k40/ups-policy.json` | Current UPS config |

### Backup

Every BAT run backs up overwritten files to `/var/backups/k40-allinone/<timestamp>/`; `/vol1` user data is untouched.

### Rollback

- Copy files back from the backup directory by original path, then restart the service or device;
- Or reflash the rootfs (erases other system-partition changes, leaves `fnos_vol` untouched);
- If boot fails after flashing, restore `backup\<timestamp>\boot_X.before.img` to the corresponding boot partition in TWRP.

### Switch back to Android

If only slot B was flashed and slot A still holds Android, boot to fastboot and run:

```bash
fastboot --set-active=a
fastboot reboot
```

You can also hold **Volume Down + Power** to enter fastboot, or run `reboot bootloader` as root in fnOS. Never overwrite both boot slots or you lose the Android fallback.

---

## Quick Troubleshooting

| Issue | Solution |
|---|---|
| Fresh system or old account? | Fresh system; use `admin / admin1234567891011` and change it immediately |
| Why two package parts? | Full ZIP exceeds GitHub's 2 GiB asset limit; join with `copy /b` before extracting |
| Slot B stops at fastboot? | Power off and hold **Volume Up + Power** to boot through Recovery |
| Settings crashes? | Run latest BAT, then Ctrl+F5; if still failing check nginx/browser logs |
| What happens after fnOS upgrade? | Frontend/nginx/base services may be overwritten; re-run BAT, or reflash rootfs if severe |
| Stuck at searching/registering network? | Wait 20–90 s; allow 1–3 min for 5G→4G fallback; check SIM/APN; restart `k40-modem-mode.service` |
| USB OTG still works? | Yes: keyboard/mouse/flash drive; use a powered hub for high-power devices |
| Process list works but disk I/O is 0? | Kernel limitation on K40 — expected |
| Is 79% / 80% charge limit OK? | Yes, but small hysteresis toggles more; 60%–80% is better for always-plugged use |
| Is USB direct supply truly zero current? | Nearly zero, not physically zero; small changes under load |
| Low-battery notice/shutdown not firing? | Check UPS master switch, `LOWBATT` mode, percentage, notification service and `journalctl -u k40-ups-policy` |
| Wrong CPU/GPU/RAM display? | Ensure BAT succeeded, Ctrl+F5, check `/usr/trim/www/assets/Setting-k40hw.js` |
| Power consumption? | About 2.0–2.4 W idle/screen-off on USB input (test value, not guaranteed) |
| How to uninstall patches? | Restore files from `/var/backups/k40-allinone/<timestamp>/` or reflash rootfs |

More questions: [FAQ](docs/FAQ_EN.md).

---

## Important Notes & Known Limitations

- **alioth only**; partitions must be prepared manually, and `fnos_vol` is never formatted.
- The default password is public — **change it immediately**. Never share EFS/modem backups, IMEI, Wi-Fi passwords or SSH private keys.
- Major fnOS upgrades may overwrite frontend assets, nginx config and base services; re-run the BAT afterwards, and expect to wait for patch updates if asset hashes change.
- MHI enumeration takes 20–90 seconds; 5G may fall back to LTE; special APNs/IoT SIMs may need manual setup.
- UPS policies rely on K40 power_supply sysfs interfaces; direct supply is software-estimated; low-battery shutdown uses the notification service and still powers off if notification fails.
- Watch heat, charge limit and battery safety for always-plugged use; there is no active cooling and heavy load throttles.
- Measured idle/screen-off USB-input power is about **2.0–2.4 W** (~2.14–2.24 W); `pm8150b-charger/current_now` reports roughly 1/5 of actual input current, so raw values severely underestimate power.
- Camera, IR, NFC, fingerprint and sensors are not validated as NAS features and may not work.
- Unofficial community project, not affiliated with Xiaomi or fnOS. Flashing or modifying system partitions can brick the device, erase data or lose modem calibration.

Full details: [Limitations & notes](docs/LIMITATIONS_EN.md).

---

## Repository Layout

```text
.
├── flash-package/              # Flash installer and device scripts (large payloads in Releases)
│   ├── 安装飞牛.bat / 安装飞牛.ps1
│   ├── 刷机说明.md
│   ├── payload/checksums.sha256
│   └── tools/arm64/*.sh
├── allinone-bat/               # All-in-one BAT source and build/verify scripts
│   ├── main_template.bat
│   ├── build_bat.py / verify_bat.py
│   ├── k40-powerkey / k40-ups-policy / server.py
│   ├── Setting-k40hw.js / index-D1auxRov.js
│   ├── k40-allinone-install.sh
│   └── plink.exe
├── rootfs-overlay/             # First-boot rootfs initialization files
│   └── usr/local/bin/ + etc/systemd/system/
├── tools/                      # Boot/initramfs build and rootfs staging scripts
│   ├── build_boot_generic.sh
│   ├── extract_boot.sh
│   ├── init_fnos_generic.sh
│   └── stage1_rootfs.sh
└── docs/                       # Chinese/English documentation
    ├── FLASHING.md / FLASHING_EN.md
    ├── FEATURES.md / FEATURES_EN.md
    ├── LIMITATIONS.md / LIMITATIONS_EN.md
    ├── FAQ.md / FAQ_EN.md
    ├── BUILD.md / BUILD_EN.md
    └── CHECKSUMS.md
```

---

## Build from Source

### Rebuild the all-in-one BAT

```bash
cd allinone-bat
python build_bat.py
python verify_bat.py
```

Output: `allinone-bat/dist/K40-fnOS-allinone-fixes.bat`. `verify_bat.py` checks that all embedded components are present; make sure `plink.exe` and the helper scripts exist before building.

### Build boot image and rootfs

```bash
bash tools/build_boot_generic.sh
bash tools/stage1_rootfs.sh
```

Full steps, dependencies and privacy-cleaning checklist: [Building from source](docs/BUILD_EN.md).

---

## Documentation

| Document | Contents |
|---|---|
| [Flashing guide](docs/FLASHING_EN.md) / [中文](docs/FLASHING.md) | Partition preparation, TWRP steps, slot A/B boot, rollback |
| [Features & patches](docs/FEATURES_EN.md) / [中文](docs/FEATURES.md) | Power key, CPU/GPU/RAM display, process list fix, UPS charging/direct supply, sidebar |
| [Limitations & notes](docs/LIMITATIONS_EN.md) / [中文](docs/LIMITATIONS.md) | Known limits, compatibility, privacy, power draw, upgrade notes |
| [FAQ](docs/FAQ_EN.md) / [中文](docs/FAQ.md) | Boot issues, mobile network, switching back to Android, upgrades |
| [Building from source](docs/BUILD_EN.md) / [中文](docs/BUILD.md) | BAT build, boot image build, rootfs cleaning/packing |
| [Checksums](docs/CHECKSUMS.md) | SHA256 for release assets |

---

## Credits & Disclaimer

- Thanks to fnOS for the base system and to the community SM8250/alioth mainline and kernel porting work.
- `plink.exe` is from PuTTY 0.85 and remains under its original license; it is only used to upload patches over SSH on Windows.
- No commercial license is granted. Flashing and modifying system partitions can brick the device, erase data or lose modem calibration. Use at your own risk.