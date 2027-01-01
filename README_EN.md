# Redmi K40 (alioth) fnOS Port & All-in-One Patch

[![中文](https://img.shields.io/badge/README-中文-green)](README.md)

An unofficial community port of **fnOS (Feiniu NAS OS)** for **Redmi K40 / K40 5G / POCO F3 / Mi 11X (codename alioth, Snapdragon 870)**. This repository contains:

- **V3.2.0 full flash package (latest)**: freshly extracted read-only from the K40's fnOS on 2027-01-01 and privacy-cleaned on a PC copy, with every cumulative update up to **Linux 7.2.2-alioth #16**: kernel #16 (Issue #5 jbd2/ufshcd/md-llbitmap writeback fixes), restored USB OTG role switching, four cameras (IMX582/S5K3T2/S5K5E9/IMX355 + DW9800 autofocus) with a desktop Camera app, desktop Phone/SMS apps with two-way calls/SMS, call audio and minimal IMSD bearer, dual-channel GPS (`/location` + gpsd), NFC and sensors, hardened Venus transcoding and validated NPU, `nmbd` boot-timeout fix, retained third-party apps with personal data cleared — **no BAT run required after flashing**
- **V3.2.0 kernel source archive (uploaded alongside)**: `K40-fnOS-V3.2.0-kernel-source-7.2.2-alioth-16.tar.gz` with the complete Linux 7.2.2-alioth #16 source, final `.config`, matching `config-7.2.2-alioth-16`, `README-内核源码说明.txt` and patches under `K40-patches-v3/`
- **V3.2.0 USB driver supplement BAT (optional)**: `K40-V3.2.0-USB驱动补全.bat` (38,025,318 bytes, SHA256 `f9b99d4dc1f313ac477c548decd52727fb9fb05f764af1314edae42afda1001c`), a self-contained Windows BAT bundling 118 USB kernel modules and 110 firmware files for V3.2.0 phones — adds USB Ethernet/WiFi, storage filesystems/optical drives, HID/keyboards/controllers/tablets, USB serial, audio/MIDI, UVC capture, Bluetooth, printers, WWAN, Xbox controllers, USBTMC instruments and DisplayLink kernel drivers
- **V3.1.0 full flash package and #49 kernel source (historical)**: `K40-fnOS-V3.1.0-flashpkg.zip.001/.002` and `K40-fnOS-V3.1.0-kernel-source-7.2.2-alioth-49.tar.gz`; V3.2.0 includes every V3.1.0 feature and fix
- **V3.0.0 full flash package and #48 kernel source (historical)**: `K40-fnOS-V3.0.0-flashpkg.zip.001/.002` and `K40-fnOS-V3.0.0-kernel-source-7.2.2-alioth-48.tar.gz`
- **V2.3.2 optional desktop terminal patch (v1.0, historical)**: adds a Terminal app to the V2.3.2 touch desktop; V3.2.0 / V3.1.0 / V3.0.0 already include Terminal and the keyboard fix
- **V2.3.2 / V2.2.0 / V2.1.0 / V1.0.0 legacy packages**: Releases, tags and assets remain untouched
- Privacy cleanup and first-boot self-initialization scripts (unique device ID, SSH host keys, local modem data)
- Detailed Chinese/English flashing, feature, limitation and FAQ documentation

> **Latest release**: **V3.2.0** (2027-01-01) — cumulative updates over V3.1.0: Linux 7.2.2-alioth #16 (Issue #5 reboot fix), restored OTG role switching, four-camera drivers and desktop Camera app (lens switching/autofocus/live preview), desktop Phone/SMS apps, two-way call audio with q6voice/CS-Voice and minimal IMSD, dual-channel GPS, NFC, ambient-light/rotation sensors, hardened Venus transcoding v2 and NPU validation, `nmbd` timeout fix, plus a root filesystem remade from the 2027-01-01 real-device snapshot; the #16 kernel source archive, revised flashing guide, changelog and implementation guide are uploaded with the release. All older Releases and assets remain untouched.
>
> **Status**: community experimental port tested on fnOS 1.2.1011 / Linux 7.2.2-alioth #16. Flash at your own risk and back up first.
>
> **Default login**: `admin` / `admin1234567891011` (change it immediately after first login)
> **Web UI**: `http://<phone-ip>:5666` or `http://<phone-ip>:5667`

---

## Documentation

| Document | Contents |
|---|---|
| [V3.2.0 release notes (Chinese)](docs/V3.2.0-RELEASE.md) | **Cumulative changes since V3.1.0 (16 items)**, download files, checksums and the #16 kernel source archive |
| [V3.2.0 implementation guide (Chinese)](docs/V3.2.0-IMPLEMENTATION.md) | Implementation paths and design notes for cameras, cellular data, two-way calls/SMS, GPS and other key features |
| [V3.1.0 release notes (Chinese)](docs/V3.1.0-RELEASE.md) | Historical: cumulative changes since V3.0.0 (30 items), download files, checksums and the #49 kernel source archive |
| [V3.0.0 release notes (Chinese)](docs/V3.0.0-RELEASE.md) | Historical: cumulative changes since V2.3.2 (39 items), download files, checksums and the #48 kernel source archive |
| [V2.3.2 release notes (Chinese)](docs/V2.3.2-RELEASE.md) | Historical: cumulative changes since V2.2.0, download files and checksums |
| [Desktop terminal patch v1.0](docs/PATCH-TERMINAL_EN.md) / [中文](docs/PATCH-TERMINAL.md) | **Optional V2.3.2 patch (historical)**: adds a Terminal app to the touch desktop, with install, verify and rollback instructions |
| [V2.2.0 release notes (Chinese)](docs/V2.2.0-RELEASE.md) | Historical: changes vs. V2.1.0 |
| [Flashing guide](docs/FLASHING_EN.md) / [中文](docs/FLASHING.md) | Partition preparation, TWRP steps, slot A/B boot, rollback |
| [Features & patches](docs/FEATURES_EN.md) / [中文](docs/FEATURES.md) | Power key, CPU/GPU/RAM display, process list fix, UPS charging/direct supply, sidebar, fixed console header, app-center permission fixer, FN Connect fix, cellular fast recovery |
| [Limitations & notes](docs/LIMITATIONS_EN.md) / [中文](docs/LIMITATIONS.md) | Known limits, compatibility, privacy, power draw, upgrade notes |
| [FAQ](docs/FAQ_EN.md) / [中文](docs/FAQ.md) | Boot issues, mobile network, switching back to Android, upgrades |
| [Building from source](docs/BUILD_EN.md) / [中文](docs/BUILD.md) | BAT build, boot image build, rootfs cleaning/packing |
| [Checksums](docs/CHECKSUMS.md) | SHA256 for release assets |

---

## Releases

Prebuilt binaries are attached to **Releases**:

### V3.2.0 (latest — real-device snapshot, #16 kernel, four cameras / calls / SMS / GPS / NFC)

| File | Description |
|---|---|
| `K40-fnOS-V3.2.0-flashpkg.zip.001` + `.002` | V3.2.0 complete flash package (split because of GitHub's 2 GiB limit; 3,644,328,011 bytes when joined) |
| `K40-fnOS-V3.2.0-kernel-source-7.2.2-alioth-16.tar.gz` | **#16 kernel source archive**: complete Linux 7.2.2-alioth source, final `.config`, matching `config-7.2.2-alioth-16`, patches under `K40-patches-v3/` (including #16 Issue #5 writeback and OTG DTS patches) and README |
| `刷机说明.md` | Revised complete flashing guide (partition prep, TWRP steps, boot slots, updates, setup, recovery and limitations) |
| `V3.2.0-更新说明.md` | 16 cumulative updates since V3.1.0, implementation paths and verification summary |
| `关键功能实现路径说明.md` | Implementation paths and design notes for cameras, cellular data, two-way calls/SMS, GPS and other key features |
| `V3.2.0-下载与合并说明.txt` | Split-volume joining, SHA256 verification and first-boot notes |
| `SHA256SUMS.txt` | V3.2.0 release checksums (merged zip, both split volumes, kernel source archive and in-package payload) |
| `K40-V3.2.0-USB驱动补全.bat` | **Optional V3.2.0 USB driver supplement BAT** (asset name `K40-V3.2.0-USB-drivers-supplement.bat`, 38,025,318 bytes, SHA256 `f9b99d4dc1f313ac477c548decd52727fb9fb05f764af1314edae42afda1001c`): 118 modules + 110 firmware files in one BAT |
| `V3.2.0-USB驱动补全说明.md` | Chinese guide for the USB supplement BAT: covered devices, usage, verification and limitations |

**Join the split V3.2.0 package on Windows CMD:**

```bat
copy /b K40-fnOS-V3.2.0-flashpkg.zip.001 + K40-fnOS-V3.2.0-flashpkg.zip.002 K40-fnOS-V3.2.0-flashpkg.zip
```

Extract and run `K40-fnOS-V3.2.0-刷机包\安装飞牛.bat`. First boot initializes a unique device ID, SSH host keys and local modem data; no BAT is required. Desktop boot defaults to `combo`: the console stays on fnOS logo + IP, and while the screen is on press **Volume Up, Volume Up, Volume Down, Volume Down** to enter the touch desktop.

V3.2.0 contains all 16 cumulative updates over V3.1.0: kernel #16 (Issue #5 writeback fixes), OTG switching, four cameras and desktop Camera app, Phone/SMS apps, two-way call audio and IMSD, dual-channel GPS, NFC, sensors, Venus transcoding hardening, NPU validation, `nmbd` fix and retained third-party apps. See [V3.2.0 release notes](docs/V3.2.0-RELEASE.md) and [implementation guide](docs/V3.2.0-IMPLEMENTATION.md) for details.

### V3.1.0 (historical — release page, tag and assets unchanged)

| Asset | Description |
|---|---|
| `K40-fnOS-V3.1.0-flashpkg.zip.001` + `.002` | V3.1.0 complete flash package (split because of GitHub's 2 GiB limit) |
| `K40-fnOS-V3.1.0-kernel-source-7.2.2-alioth-49.tar.gz` | **#49 kernel source archive**: complete Linux 7.2.2-alioth source, final `.config`, matching `config-7.2.2-alioth-49`, 9 patches under `K40-patches-v3/` and README |
| `SHA256SUMS.txt` | V3.1.0 release checksums (merged zip, both split volumes and kernel source archive) |

**Join the split V3.1.0 package on Windows CMD:**

```bat
copy /b K40-fnOS-V3.1.0-flashpkg.zip.001 + K40-fnOS-V3.1.0-flashpkg.zip.002 K40-fnOS-V3.1.0-flashpkg.zip
```

Extract and run `K40-fnOS-V3.1.0-刷机包\安装飞牛.bat`. First boot initializes a unique device ID, SSH host keys and local modem data; no BAT is required. Desktop boot defaults to `combo`: the console stays on fnOS logo + IP, and while the screen is on press **Volume Up, Volume Up, Volume Down, Volume Down** to enter the touch desktop.

V3.1.0 contains all 30 cumulative updates over V3.0.0, including kernel #49 (built-in GPIO proxy fixing Arch Linux audio), full Wi-Fi/mobile-network panels, 1.2 s control-center long-press jump, unified CPU/GPU status, screenshot/recording floating bar, audio gain, compatible transcoding and multi-app playback fixes, input-method fix, 10W charger fix, thermal policy updates and 7-day cache cleanup. See [V3.1.0 release notes](docs/V3.1.0-RELEASE.md) for the full changelog, checksums and #49 kernel source notes.

### V3.0.0 (historical — release page, tag and assets unchanged)

| Asset | Description |
|---|---|
| `K40-fnOS-V3.0.0-flashpkg.zip.001` + `.002` | V3.0.0 complete flash package (split because of GitHub's 2 GiB limit) |
| `K40-fnOS-V3.0.0-kernel-source-7.2.2-alioth-48.tar.gz` | **#48 kernel source archive**: complete Linux 7.2.2-alioth source, final `.config`, 7 patches under `K40-patches-v3/` and README |
| `SHA256SUMS.txt` | V3.0.0 release checksums (merged zip, both split volumes and kernel source archive) |

**Join the split V3.0.0 package on Windows CMD:**

```bat
copy /b K40-fnOS-V3.0.0-flashpkg.zip.001 + K40-fnOS-V3.0.0-flashpkg.zip.002 K40-fnOS-V3.0.0-flashpkg.zip
```

Extract and run `K40-fnOS-V3.0.0-刷机包\安装飞牛.bat`. First boot initializes a unique device ID, SSH host keys and local modem data; no BAT is required. Desktop boot defaults to `combo`: the console stays on fnOS logo + IP, and while the screen is on press **Volume Up, Volume Up, Volume Down, Volume Down** to enter the touch desktop.

V3.0.0 contains all 39 cumulative updates over V2.3.2, including kernels #46/#47/#48, FT8756 touch fix, GPU rendering and 90/120 Hz, expanded desktop apps/interaction, and performance/monitoring improvements. See [V3.0.0 release notes](docs/V3.0.0-RELEASE.md) for the full changelog, checksums and #48 kernel source notes.

### V2.3.2 (legacy — release page, tag and assets unchanged)

| Asset | Description |
|---|---|
| `K40-fnOS-V2.3.2-flashpkg.zip.001` + `.002` | V2.3.2 complete flash package (split because of GitHub's 2 GiB limit) |
| `SHA256SUMS.txt` | V2.3.2 release checksums |
| `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip` | **Optional patch**: Terminal app for the V2.3.2 touch desktop (no reflash or reboot, one-command rollback) |
| `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip.sha256` | Optional patch SHA256 checksum file |

**Join the split V2.3.2 package on Windows CMD:**

```bat
copy /b K40-fnOS-V2.3.2-flashpkg.zip.001 + K40-fnOS-V2.3.2-flashpkg.zip.002 K40-fnOS-V2.3.2-flashpkg.zip
```

Extract and run `K40-fnOS-V2.3.2-刷机包\安装飞牛.bat`. First boot initializes a unique device ID, SSH host keys and local modem data; no BAT is required. Desktop boot defaults to `combo`: the console stays on fnOS logo + IP, and while the screen is on press **Volume Up, Volume Up, Volume Down, Volume Down** to enter the touch desktop.

See [V2.3.2 release notes](docs/V2.3.2-RELEASE.md) for the full changelog, limitations and checksums. For the optional desktop terminal patch, see [Desktop terminal patch](docs/PATCH-TERMINAL_EN.md).

### V2.2.0 (legacy — release page, tag and assets unchanged)

| Asset | Description |
|---|---|
| `K40-fnOS-V2.2.0-flashpkg.zip.001` + `.002` | V2.2.0 complete flash package (all V2.2.0 patches, QNN/AI components and control panel built in) |
| `SHA256SUMS.txt` | V2.2.0 release checksums |

```bat
copy /b K40-fnOS-V2.2.0-flashpkg.zip.001 + K40-fnOS-V2.2.0-flashpkg.zip.002 K40-fnOS-V2.2.0-flashpkg.zip
```

See [V2.2.0 release notes](docs/V2.2.0-RELEASE.md).

### V2.1.0 (legacy — release page, tag and assets unchanged)

| Asset | Description |
|---|---|
| `K40-fnOS-V2.1.0-flashpkg.zip.001` + `.002` | V2.1.0 complete flash package (all V2.1.0 patches and QNN/AI components built in) |
| `SHA256SUMS.txt` | V2.1.0 release checksums |

```bat
copy /b K40-fnOS-V2.1.0-flashpkg.zip.001 + K40-fnOS-V2.1.0-flashpkg.zip.002 K40-fnOS-V2.1.0-flashpkg.zip
```

See [V2.1.0 release notes](docs/V2.1.0-RELEASE.md).

### V1.0.0 (legacy, assets unchanged)

| Asset | Description |
|---|---|
| `K40-fnOS-flashpkg.zip.001` + `.002` | V1.0.0 complete flash package (run the BAT after flashing) |
| `K40-fnOS-allinone-fixes.bat` | V1.0.0 all-in-one Windows patch script |
| `SHA256SUMS.txt` | V1.0.0 release checksums |

```bat
copy /b K40-fnOS-flashpkg.zip.001 + K40-fnOS-flashpkg.zip.002 K40-fnOS-flashpkg.zip
```

---

## Quick Start

1. **Prepare partitions manually**: unlock the bootloader and create `fnos_root` (ext4, ≥ 24 GiB recommended, 12 GiB minimum) and `fnos_vol` (for the storage pool) in TWRP/partition tools. The installer **never partitions or formats**.
2. **Boot TWRP**: enter TWRP Recovery, connect USB, and confirm `adb devices` lists the phone.
3. **Flash fnOS**: extract the joined package and run `安装飞牛.bat`. Choose slot A or B, confirm the slot twice, then type `YES`. The installer backs up the original boot image.
4. **Boot**: slot A normally boots fnOS. For slot B, power off and hold **Volume Up + Power** to boot through Recovery.
5. **Log in**: open `http://<phone-ip>:5666`, log in with `admin` / `admin1234567891011`, change the password immediately, and connect your own Wi-Fi.
6. **Create a storage pool**: use `fnos_vol` in fnOS Storage.
7. **V3.2.0 / V3.1.0 / V3.0.0 / V2.3.2 / V2.2.0 / V2.1.0 users**: nothing else to install — every patch, AI service and new service is preinstalled. V3.2.0 / V3.1.0 / V3.0.0 default to the `combo` desktop boot gate: while the screen is on, press **Volume Up, Volume Up, Volume Down, Volume Down** to enter the touch desktop, or switch to auto/off in the K40 control panel or desktop settings. V1.0.0 users (or after a major fnOS upgrade that overwrites patches) can run `K40-fnOS-allinone-fixes.bat` with the K40 LAN IP, username (`admin`) and password (V3.2.0 / V3.1.0 / V3.0.0 / V2.3.2 include `k40-fnos-guard` to verify/repair K40 adaptations after upgrades).

See [Flashing guide](docs/FLASHING_EN.md) for details.

---

## Feature Summary

### Flash package / Linux support

- **Linux 7.2.2-alioth #16** kernel + generic initramfs (#16 carries Issue #5 jbd2 checkpoint/ufshcd/md-llbitmap writeback fixes, restored OTG DTS, and four-camera/sensor/NFC modules; inherits #46 charger re-enable and UPS hysteresis, #47 logging/USB network extensions, #48 FT8756 touch fix and #49 built-in GPIO proxy fixing Arch Linux audio): locates the root partition by GPT `PARTLABEL=fnos_root` without hardcoding device names.
- **GPU**: Adreno 650/GMU firmware and Venus V4L2 hardware video encode/decode (`venus-core/dec/enc`).
- **Wireless**: ath11k/QCA6390 Wi-Fi, Bluetooth firmware and drivers.
- **Cellular**: SDX55M firmware, MHI/ESOC/rmtfs/mhi_wwan, ModemManager integration, 4G/5G self-healing scripts.
- **Other**: audio/speakers, display/touch, battery/fast charging, USB networking, SSH, USB OTG, fnOS lockless md bitmap compatibility, Photos write-permission fix.
- **Privacy cleaning**: no original Wi-Fi password, SSH keys, IMEI/EFS/calibration, Photos DB, logs or personal files. On first boot, `/var/lib/rmtfs` is populated from the **phone's own modem partitions**, and SSH host keys and machine-id are regenerated.

### What's new in V3.2.0 (vs. V3.1.0, 16 cumulative items)

- **Kernel and boot**: #16 integrates the Issue #5 writeback fixes (jbd2 checkpoint `nr_to_scan` accounting, ufshcd `TASK_UNINTERRUPTIBLE`, md-llbitmap timeout `wake_up()`); DTS restores USB OTG (`dr_mode="otg"; usb-role-switch`, verified `net → host → net`); generic boot image rebuilt with the #16 kernel and current DTB.
- **Desktop, telephony and interaction**: desktop Phone and SMS apps (two-way SMS, `+86`/11-digit conversation normalization, long-press delete with confirmation, auto-refresh coupled to the notification island; dial/answer/hang-up/call log and automatic call-audio lifecycle); `k40-voice-audio` routes WCD9380 main/secondary mics, `TERT_TDM_RX Voice Mixer CS-Voice` and holds `hw:0,1` for Q6Voice/CVP; minimal IMSD (`k40_imsd.py`, QRTR service 770) provides the IMS bearer; SLPI/HexagonRPCD/iio-sensor-proxy bring up ambient light and rotation; NXP SN100T NFC is exposed through a Control Center tile with read-only card verification.
- **Four cameras**: IMX582 main, S5K3T2 front (mainline v6 driver port), S5K5E9 macro and IMX355 ultra-wide all probe and stream, with DW9800 VCM contrast autofocus; libcamera 0.5.2 soft ISP and persistent `k40-cam-stream` feed the desktop Camera app with four-lens switching, capture, live preview, corrected brightness/color cast/clockwise rotation, 30 fps target and real-time latency readout.
- **GPS and media**: SDX55M QMI LOC initialization fix; dual access via `/location` JSON (plus Control Center toggle) and `k40-gps-bridge` → gpsd; Venus transcoding `k40-venc-fix.so` v2 (LRU/mutex/lifecycle hooks) verified over a 6-segment HLS output; NPU MobileNetV2 and SCRFD+MobileFaceNet validated.
- **Maintenance and image**: fixes `nmbd` boot timeout; keeps DDNS-GO, fygo-browser and xunlei binaries while clearing app data and making them self-contained under `/usr/local/apps/@app*`; clears personal data and regenerates identity/keys/certificates; remakes rootfs and generic boot from the 2027-01-01 device snapshot, with the #16 kernel source archive, revised flashing guide, changelog and implementation guide uploaded alongside.

Full 16-item changelog, checksums and #16 kernel source notes: [V3.2.0 release notes](docs/V3.2.0-RELEASE.md); implementation paths: [V3.2.0 implementation guide](docs/V3.2.0-IMPLEMENTATION.md).

### What's new in V3.1.0 (historical, vs. V3.0.0, 30 cumulative items)

- **Kernel & boot**: #49 keeps `reset-gpios = <&tlmm 114 GPIO_ACTIVE_HIGH>` for `speaker-amp@40/41` and changes `CONFIG_GPIO_SHARED_PROXY` to `=y`, building `gpio-shared-proxy` into the kernel and fixing the missing-module CS35L41 probe failure/silence on Arch Linux; `systemd-modules-load` failure cleared; USB DHCP no longer blocks boot; Arch module-load cleanup.
- **Desktop & interaction**: System Status adds full Wi-Fi (toggle/scan/connect/disconnect/saved/forget/hidden network) and mobile-network panels (data toggle/registration/carrier/tech/signal/IPv4/reconnect/modem restart/5G-4G preference/APN); long-press **1.2 s** on Wi-Fi/mobile tiles in Control Center jumps to the matching System Status section; unified CPU/GPU status shows usage percent + integer temperature and adds a CPU-usage floating chip; keep-screen-on, battery/charging detail card, charging-power chip, custom wallpaper, System Status quick navigation and layout backup/restore; translucent screenshot/recording floating bar draggable anywhere on screen (no handle), recording pause/resume/stop with paused time excluded from duration; screenshot 1 s delayed silent, recording 3 s countdown cancellable; desktop CPU usage reduced.
- **Audio**: new `k40-audio-init` waits for the fnOS sound card and configures the `TERT_TDM_RX_0 Audio Mixer MultiMedia1` route; CS35L41 `LCV/RCV Digital PCM` 817 → 865 (+6 dB); old Control Center notice removed and legacy `/etc/asound.conf` removed.
- **Media playback & IME**: ffprobe compatibility detection plus `/media-info`, `/media-prepare`, `/media-photo-info`, `/v-stream-proxy` and `/media-audio-prepare`; HEVC Main10 4K transcoded to H.264+AAC compatible cache (libx264, 1080p); Photos, Media app and fnOS file-manager playback fixed; cross-app media isolation prevents audio races/overlap; IME bridge now marks every child frame, fixing virtual-keyboard launch in Photos, Media and fnOS apps.
- **Charging & thermal**: `k40-ups-policy` detects DCP/CDP and sets FCC=1.8A with synced `restore_current`, fixing the 5V/2A 10W charger charging at only 900 mA; weights CPU 20% / GPU 20% / battery 20% / board 15% / modem 10% / charger IC 10% / Wi-Fi 5%; weighted thresholds limit **50°C**, force **58°C**, reboot **66°C**; single-module thresholds lowered by 5°C for modem 73/83/91, Wi-Fi 70/80/90 and board 67/77/87; thermal notifications now use the `last_trigger` snapshot instead of live cooled-down temperature.
- **Maintenance & image**: `k40-media-cache-clean` runs daily at 00:00 and deletes files older than 7 days under `/var/cache/k40-media/`; app-center gains a `k40_nperm_shim.so` `LD_PRELOAD` drop-in; `/etc/sudoers.d/k40-admin` added; root filesystem re-extracted read-only and cleaned from the 2026-12-30 device, generic boot repacked with #49 kernel, all app binaries and generic defaults retained.

Full 30-item changelog, checksums and kernel source notes: [V3.1.0 release notes](docs/V3.1.0-RELEASE.md).

### What's new in V3.0.0 (historical, vs. V2.3.2, 39 cumulative items)

- **Kernels #46/#47/#48**: PM8150B `device/recharge` re-enable node and UPS charge hysteresis; QRTR log downgrade, `/proc/<pid>/io`, and `qcom-cpufreq-hw` icc fallback; `cdc_mbim`/`huawei_cdc_ncm` and related USB network drivers; FT8756 touch fix for CRC fallback, invalid-contact filtering and lift-slot release.
- **GPU-rendered desktop & display**: Weston on Mesa/freedreno with Chromium ANGLE GL / GPU rasterization / zero-copy; `repaint-window=1ms` and `Nice=-10` for responsive touch; **90/120 Hz** refresh setting; status bar/lock screen aligned to the camera cutout; GPU usage display fixed.
- **Desktop apps & interaction**: 16-icon home grid, all-apps drawer and global search, icon/Dock drag sorting and lock, Dock power button, **bottom navigation order setting** (keyboard position fixed), upgraded control center; new Notes, Clock/Calendar (lunar calendar), Calculator, Clipboard, Transfer and Screenshot/Screen recording apps; split-screen, improved browser, virtual keyboard/IME bridge, terminal keyboard fix, notification center and readability polish.
- **Performance, monitoring & remade image**: reduced desktop polling, Chromium cache tuning, automatic log/backup cleanup, disk cleanup, service dependency cleanup, restored first-boot services; root filesystem re-extracted read-only and cleaned from the 2026-12-28 device, generic boot repacked with #48 kernel, all app binaries and generic defaults retained.
- **Kernel source uploaded with the release**: `K40-fnOS-V3.0.0-kernel-source-7.2.2-alioth-48.tar.gz` (complete Linux 7.2.2-alioth source + `.config` + 7 patches under `K40-patches-v3/`).

Full 39-item changelog, checksums and kernel source notes: [V3.0.0 release notes](docs/V3.0.0-RELEASE.md).

### What's new in V2.3.2 (vs. V2.2.0, historical)

- **K40 touch desktop suite**: Weston + Chromium kiosk on tty1 runs the fnOS desktop and control center directly on the phone, with app grid, recents, four themes, desktop settings, toggleable home chips (local IP shown by default), built-in offline-pinyin 26-key CN/EN virtual keyboard, 3×3 pattern / 6-digit PIN lock screen, and a three-state boot gate `combo` (default; press **Volume Up, Volume Up, Volume Down, Volume Down** while the screen is on at the fnOS logo console) / `auto` / `off`, shared by desktop settings and the K40 control panel. A standalone desktop installer v1.1.1 is also provided separately.
- **Power key and screen-off fix**: `k40-powerkey` uses DRM DPMS with backlight/`fb_blank` fallback and records `off_seq` screen-off events for desktop pre-locking; in desktop mode it releases DRM to Weston, controls only the backlight and disables its own auto screen-off.
- **Linux #44 kernel and NUT/UPS stability**: fixes `qcom_pm8150b_charger` overriding the userspace FCC limit with 4A/1.8A at the 79%/80% battery boundary via an `fcc_user_limit` cap; `k40-nut-ups` adds 15-second charger-status debounce and 3-point median filtering to remove current pulses and `OL ↔ OL CHRG` flaps.
- **Control panel additions and hardening**: new AI acceleration, system monitor/diagnostics export, scheduler (mobile data/Wi-Fi/screen/charge-window), and notification center (Webhook/SMTP email) pages; performance/eco modes only adjust CPU/GPU frequency caps; UPS rules sync bidirectionally with fnOS System Settings; all panel POST actions require the `X-K40-Action-Token`; K40 log rotation and `upowerd` log filtering.
- **System fixes**: native `ssh.service` now owns port 22 (removing the conflicting `k40-ssh.service` that caused SSH resets / missing banners); `k40-smb-auto` / `k40-vol00-perms` process only USB paths and leave `/vol1` untouched; `k40-fnos-guard` auto-restores `www-patch` and nginx injections.
- **Privacy cleanup**: PC-side copy removes DDNS-GO, fygo-browser, Xunlei, Photos/recycle-bin data, FN account/remote and domain certificates, personal Wi-Fi/DHCP/Samba state, old SSH keys, desktop Chromium profile/lock password, and all `k40-battery-audit-*` temporary monitor scripts, services and data.

Full changelog, checksums and limitations: [V2.3.2 release notes](docs/V2.3.2-RELEASE.md).

### What's new in V2.2.0 (vs. V2.1.0)

- **Unified K40 Control Panel**: entry in the fnOS desktop with Overview / Network / Traffic / SMS / External Storage / Power & Screen / Thermal / Backup tabs, covering mobile data, Wi-Fi, USB OTG, UPS policy, screen, SMS forwarding, SMB auto-share, traffic alerts, thermal guard and config backup/restore; risky actions require confirmation.
- **NUT UPS and battery policy**: `k40-nut-ups` registers `qcom-battery` as a NUT UPS so fnOS Settings shows battery level, charge/discharge and AC state; default charge window 70%–80% with USB direct supply and ±2% hold, low-battery threshold (default 30%) notification + 2-minute shutdown, and power-restore cancellation/recovery hooks.
- **Weighted multi-sensor thermal guard**: `k40-thermal` combines CPU / GPU / battery / modem / Wi-Fi / mainboard / charger-IC temperatures (weighted thresholds 48°C limit, 56°C force-stop, 66°C thermal reboot) plus per-sensor limits, with hysteresis, cooldown and reboot cooldown; configurable from the panel.
- **USB Type-C mode manager**: `k40-usb-mode` supports Network (NCM) / OTG Host mode with status detection, switch logs, pre-switch uplink check, prevention of switching to network mode without another uplink (avoiding lockout), automatic rollback on failure/timeout, and restoring the last good mode at boot.
- **Screen and power**: power-button short press turns the hardware panel off/on, long press shuts down, auto screen-off after 5 minutes; default boot brightness 20% and panel brightness 1–100% control (also in the right quick sidebar); remote modem/baseband restart.
- **Mobile network, traffic and SMS**: auto-switch to cellular when both wired and Wi-Fi have no uplink; traffic usage and quota alerts (default 30 GB, 80/90/100%); reading existing baseband SMS, OTP extraction, local notifications, Webhook forwarding and clearing. The SMS page states the limitation explicitly: without IMS/VoLTE registration, real over-the-air SMS cannot be guaranteed; further SMS development has stopped.
- **External storage and automatic SMB**: `k40-vol00-perms` normalizes permissions; `k40-smb-auto` publishes mounted `/vol00` USB volumes as SMB shares and reports status in the panel; the panel can safely eject a volume.
- **Config backup/restore and upgrade guard**: `k40-backup` periodically backs up `/etc`, K40 tools/panel, `/var/lib/k40`, network/modem/Samba settings to `/vol1/k40-backup/auto`, keeping 7 automatic backups and 3 pre-restore snapshots; the panel supports create/restore (with pre-restore snapshot and double confirmation); `k40-fnos-guard` checks/repairs K40 units, nginx drop-ins and panel entry after fnOS upgrades.
- **Reliability**: enables `/dev/watchdog0` with systemd watchdog (`RuntimeWatchdogSec`/`RebootWatchdogSec` = 30 s); tracks clean-shutdown markers, abnormal reboot count, pstore and PMIC power-on reason; recovery hook restarts key services when power returns.
- **Stronger privacy cleanup**: removes Wi-Fi/NetworkManager configs, DDNS-GO / fygo-browser / Xunlei and their users/UI, old FN Connect certificates/domains, trim license, SSH host keys, Photos/media/PostgreSQL data, personal Samba shares, K40 panel backup/SMS/traffic/thermal runtime data, QNN experiment libraries and test files; generic defaults remain and identity/keys are regenerated on first boot.

Full changelog, checksums and limitations: [V2.3.2 release notes](docs/V2.3.2-RELEASE.md); historical V2.2.0 notes: [V2.2.0 release notes](docs/V2.2.0-RELEASE.md).

### 🔥 QNN / Hexagon CDSP AI Acceleration (introduced in V2.1.0)

V2.1.0 wires the Snapdragon 870's **Hexagon 698 CDSP** into fnOS Photos' AI workflow: controlled by the system AI-acceleration toggle, called by the Photos AI manager, with automatic CPU fallback and real NPU usage in Resource Monitor. V3.2.0 / V3.1.0 keep this pipeline and all components unchanged.

**Architecture & principle**

- **Accelerator**: Hexagon 698 CDSP (V66, with Hexagon Tensor Accelerator) — not Adreno GPU, not ARM CPU.
- **Stack**: Qualcomm QNN 2.32.6.250402 with the **V66 DSP backend** (`libQnnDsp.so` / `libQnnDspV66Stub.so` / `lib/hexagon-v66/unsigned/libQnnDspV66Skel.so`), not the V68+ HTP path.
- **Execution path**: 8-bit quantized QNN DSP model (`.so`) → ARM-side `qnn-net-run` → `libQnnDsp.so` → FastRPC `/dev/fastrpc-cdsp` → CDSP `remoteproc1` → Hexagon 698 inference.
- **Split of work**: ARM handles image decode, resize, NMS, 5-point landmark alignment and normalization; CDSP runs the quantized convolution/matrix layers. `k40-cdsp.service` starts `remoteproc1` at boot and waits for `/dev/fastrpc-cdsp`.

**Call path**

1. **Setting**: System Settings → AI acceleration → `Qualcomm Hexagon NPU`; stored as `setting-hardware-id` in `ai_manager`'s PostgreSQL `kv` table.
2. **Photos face task**: `ai_manager` runs `/usr/trim/lib/ai_manager/com.trim.face_det/cp311/face_det.bin`, a QNN wrapper. Only when the NPU is selected, CDSP state is `running`, `/dev/fastrpc-cdsp` exists and QNN files are complete, it execs `/opt/qnn/official_face/qnn_face_det_server.py`; otherwise it falls back to the original CPU binary `face_det.bin.orig`.
3. **Official RPC bridge**: the QNN service listens on `/run/com.trim.face_det_internal.sock` (0600), implements `healthCheck` / `inferFaceDet`, and uses QNN official `libofficial_det.so` + `libofficial_rec.so` to return 512-d embeddings and face boxes.
4. **Standalone face API**: `k40-qnn-face.service` on `:8100` exposes `/health`, `/detect`, `/faces`, `/embed` using SCRFD-500M (640×640) + MobileFaceNet `w600k_mbf` (112×112, 512-d), returning boxes, 5-point landmarks and L2-normalized embeddings.
5. **NPU usage accounting**: the kernel lacks `CONFIG_QCOM_STATS`, so `qcom-stats-provider.service` provides a user-space `/run/qcom_stats/cdsp`; QNN tasks accumulate 19.2 MHz busy ticks via `cdsp_busy_mark.py`, and `libhwinfo`/Resource Monitor computes NPU percentage. The earlier ~1-minute false-100% tail after face tasks is fixed.

**What it does and what gets faster**

- **Built-in models**: SCRFD-500M face detection and MobileFaceNet face recognition (8-bit QNN DSP); fnOS official `det.onnx` / `rec.onnx` converted to 8-bit DSP libraries (`libofficial_det.so` / `libofficial_rec.so`) for the official Photos AI face pipeline.
- **Workloads**: batch face detection, 5-point landmark alignment, 512-d embedding extraction, face clustering / similar-face search, incremental scans of new photos, and HTTP API use from scripts/third-party tools. Additional 8-bit QNN DSP models can be added with the same conversion flow.
- **Speedup**: during bulk album scans, multi-face photos and repeated clustering, detection/embedding inference is offloaded from ARM CPU to CDSP, leaving CPU headroom for PostgreSQL, thumbnails and services. Measured on K40: SCRFD detection ~190–270 ms; 2 faces detect + batch recognize ~410–450 ms; single 112×112 embedding ~200 ms (includes `qnn-net-run` startup; varies with resolution, face count and load).
- **Accuracy**: QNN 8-bit embeddings vs ONNX Runtime FP32 show ~0.92–0.96 cosine similarity; boxes and scores are essentially consistent.
- **Scope**: `k40-clip.service` (`:8101`, MobileCLIP image/text embeddings and zero-shot classification) uses **ONNX Runtime CPU**, not QNN/CDSP; video transcoding uses Venus V4L2. QNN is not generic plug-and-play for arbitrary models — new models still need offline conversion and quantization calibration.

See [V2.1.0 release notes](docs/V2.1.0-RELEASE.md) for full details, interfaces and verification.

### All-in-one patches (built into V3.2.0 / V3.1.0 / V3.0.0 / V2.3.2 / V2.2.0 / V2.1.0; available as BAT for V1.0.0)

| Feature | Description |
|---|---|
| Power key | Single click toggles screen on/off; hold ≥ 3 s to shut down; auto screen-off after 5 min with screen on |
| Hardware info | Proper CPU/GPU model, architecture and core counts; RAM type/speed/size |
| Resource manager | Fixes empty process/service lists (`resmon_service` patch) |
| UPS charging | Adds charge lower/upper limits under Settings → Power & Hardware → UPS |
| Low-battery shutdown | Adds percentage input for “until battery low”; shows notification “电量低于设定值，将于2min后自动关机” and shuts down after 2 minutes |
| USB direct supply | After reaching the charge limit, enables direct supply mode; threshold shares the charge upper limit so the battery barely charges/discharges |
| Right sidebar | Adds a battery card showing charge, UPS rule and power connection; resizes cards for readability |
| Fixed console header | Keeps fnOS logo, hostname, login IP and Web UI address pinned at the top of tty1 while kernel/system logs scroll below; masks the failing `adsprpcd_audiopd.service` to stop the 5-second FastRPC `No session available` log flood |
| App-center permission fixer | Automatically restores missing execute bits on `/vol1/appcenter-downloads/*-tpk` and DDNS-GO directories, fixing `permission denied` / “script failed for unknown reason” when installing DDNS-GO and similar apps |
| App-center shared directory permissions | Also repairs `/vol1/@appshare` and `/vol1/@appshare/fnosBrowser`, fixing the Chrome/fygo-browser error “cannot create browser data or download directory” |
| Photos ACL & ownership guard | Ensures `/vol1/@appmeta/trim.photos` keeps `user:postgres:--x` ACL and watches `/vol1/1000/Photos` to normalize root-owned uploads/backups to `admin:Users`, fixing recycle-bin permanent delete failures |
| FN Connect fix | Adds a `trim_nginx` drop-in with `PrivateTmp=false` to fix `Ngx status: 100000101` / `FN Gateway Issue 100000101`; generates/synchronizes a unique `/etc/device_id` and `/usr/trim/etc/machine_id` to avoid `Got Account Unbind` and `401 Access token invalid` caused by duplicate image IDs |
| Cellular 5G fast self-heal | Shortens the forced LTE fallback threshold from 120 s to 30 s when 5G registration gets stuck, reducing the ~2-minute outage that drops FN remote access |
| Four-carrier APN | Configures Telecom (`ctnet`), Unicom (`3gnet`), Mobile (`cmnet`) and Broadnet (China Broadnet 46015 / `cbnet`) NetworkManager profiles, with automatic matching in `k40-data` / `k40-cell-watch`; the Web mobile-network APN selector also lists all four incl. Broadnet |
| zram swap | Enables `/dev/zram0` + zstd compressed swap (50% RAM, capped at 4 GiB, priority 100) at boot |
| Chromium & certificate environment | Installs Chromium automatically; the current fnOS certificate backend defaults to Let's Encrypt production (no staging toggle) |

### Fixed console header details

- Installs `/usr/local/bin/k40-console-header`, `k40-console-header.service` and a `getty@tty1` drop-in `10-k40-header.conf` (`TTYReset=no`, `TTYVHangup=no`, `TTYVTDisallocate=no`).
- Adds `-i` to the `agetty` invocation in `getty@tty1`'s `override.conf` when missing, so the login prompt no longer clears the screen; the original file is backed up under `/var/backups/k40-allinone/<timestamp>/`.
- Parses `/etc/issue` for the logo, OS version, hostname, IPv4 addresses and Web UI port, and refreshes automatically when the IP changes.
- Reserves about 14 fixed lines at the top and uses a terminal scroll region (DECSTBM) so logs scroll below.
- Masks `adsprpcd_audiopd.service` (audio protection domain only), which otherwise retries every 5 seconds and floods FastRPC `No session available` kernel logs; CDSP/QNN is unaffected.

### App-center permission fixer details

- Installs `/usr/local/bin/k40-appcenter-permfix` and `k40-appcenter-permfix.service` (enabled at boot).
- Uses inotify plus a periodic fallback scan on `/vol1/appcenter-downloads/*-tpk`, the DDNS-GO directories under `@appcenter/@appdata/@appmeta`, and `/vol1/@appshare` + `/vol1/@appshare/fnosBrowser`; adds missing `x` bits (`755`) and makes `server/ddns-go-*` executable.
- Ensures `/vol1/@appmeta/trim.photos` keeps the `postgres` traverse ACL and watches `/vol1/1000/Photos` to chown root-owned photo files to `admin:Users`, fixing recycle-bin permanent-delete permission errors.
- Only touches missing permission bits or abnormal Photos ownership; other user data is not modified. Useful for app packages that declare `run-as: package` (DDNS-GO, fygo-browser, etc.).
- Inspect with `systemctl status k40-appcenter-permfix.service` and `journalctl -u k40-appcenter-permfix -n 50`.

### FN Connect fix details

- Gateway check: installs `/etc/systemd/system/trim_nginx.service.d/20-k40-shared-tmp.conf` (`PrivateTmp=false`) so nginx shares the host mount namespace with `network_service`; `/proc/<nginx>/exe` returns to `/usr/trim/nginx/sbin/nginx` and `Ngx status: 100000101` no longer occurs.
- Device identity: every device flashed from the shared image had the same `/etc/device_id` (`be518d480b214e8a8d101bbd85ae1fe1`), and trim's `machine_id` derives from it. The script generates a new 32-hex ID only when the current file is the legacy default or invalid, then writes `/usr/trim/etc/machine_id` as the new device ID + 8-hex suffix. Existing unique IDs are preserved and never rotated on repeated runs.
- `accountsrv` and `trim_connect` are restarted only when an ID actually changes; original files are backed up under `/var/backups/k40-allinone/<timestamp>/`. After the first upgrade from an old image, sign out and sign back into the FN account once; re-running the BAT will not change the ID.
- Verification: `systemctl show -p PrivateTmp --value trim_nginx` should return `no`; the first 32 characters of `/etc/device_id` and `/usr/trim/etc/machine_id` must match and not equal the legacy ID; the run id in `/var/log/trim-connect/pxy.info.log` should start with the new ID.

### Cellular 5G fast recovery

- After a 5G NR registration rejection or 5G cell loss, the ported SDX55 modem can get stuck in `state=4, tech=0` without autonomously falling back to LTE, taking the whole system offline.
- The script installs `/etc/systemd/system/k40-modem-mode.service.d/10-k40-fast-recover.conf` with `K40_MODE_BAD=30`, reducing the forced LTE fallback wait from 120 s to 30 s. If a write-back to 5G fails again, the script locks LTE for the rest of the boot to prioritize network and FN remote availability.

See [Features & patches](docs/FEATURES_EN.md).

---

## Important Notes

- Only for **alioth** (Redmi K40 / K40 5G / POCO F3 / Mi 11X).
- Partitions must be created **manually**; `fnos_vol` is never formatted by the installer.
- The default password is public in these docs — **change it immediately**.
- fnOS major updates may overwrite frontend/service/`getty@tty1` configuration; **re-run the BAT** or use V3.2.0 / V3.1.0 / V3.0.0 / V2.3.2's `k40-fnos-guard` after upgrading (it auto-restores `www-patch` and nginx injections). V3.2.0 / V3.1.0 / V3.0.0 / V2.3.2 / V2.2.0 / V2.1.0 packages already include all patches.
- The app-center permission fixer watches the `/vol1` volume by default; adapt the paths in the script if your storage pool is mounted elsewhere.
- For always-plugged NAS use, watch thermals and battery safety. Measured idle USB-input power was about 2.0–2.4 W in the test setup; this is not a guarantee.
- Running the new BAT over an older version or a manually patched FN setup is safe: existing unique `device_id`/`machine_id` values are preserved, matching drop-ins do not restart nginx/cellular services, and every overwritten file is backed up first.
- When 5G is unstable the script first tries to restore 5G and locks LTE after repeated failures; if FN remote access is critical, consider locking LTE manually (see FAQ).
- Unofficial community project, not affiliated with Xiaomi or fnOS.

Full details: [Limitations & notes](docs/LIMITATIONS_EN.md), [FAQ](docs/FAQ_EN.md).

---

## Repository Layout

```text
.
├── flash-package/              # Installer scripts and device scripts (large payloads in Releases)
├── allinone-bat/               # All-in-one BAT source and build/verify scripts
│   ├── 20-k40-shared-tmp.conf              # nginx PrivateTmp=false (FN Connect gateway)
│   ├── k40-fn-identity-fix.py              # idempotent device_id / machine_id fix
│   ├── 10-k40-fast-recover.conf            # 30 s cellular 5G fallback threshold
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