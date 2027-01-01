# Redmi K40 (alioth) fnOS Generic Flash Package

> Supported devices: Redmi K40 / K40 5G / POCO F3 / Mi 11X (codename **alioth**, Snapdragon 870)
> Version: **V3.2.0** — freshly extracted read-only from the 2026-12-30 K40 fnOS and privacy-cleaned on a PC copy; all cumulative updates up to Linux 7.2.2-alioth #16, the GPU-rendered touch desktop, full Wi-Fi/mobile-network System Status, audio/media/thermal updates and new control-panel services are built in, **no BAT run required after flashing**.
> Kernel: **Linux 7.2.2-alioth #16** (generic boot image + matching rootfs modules). The complete #16 kernel source archive is also uploaded with the Release.
> Method: **Option 1** — restore the fnOS rootfs and write boot only. **No automatic partitioning, no formatting, `fnos_vol` untouched.**
> Default login: `admin` / `admin1234567891011` — change it immediately.
> Web UI: `http://<phone-ip>:5666` or `http://<phone-ip>:5667`

---

## 1. Manual Partition Preparation

The installer only checks partitions; it never creates or formats them. Unlock the bootloader first, then create in TWRP or a partition tool:

| GPT PARTLABEL | Size | Filesystem | Purpose |
|---|---:|---|---|
| `fnos_root` | ≥ 24 GiB recommended, 12 GiB minimum | **ext4** | fnOS system partition (its contents will be erased on install) |
| `fnos_vol` | As needed, e.g. ≥ 16 GiB | Blank / unformatted recommended | Used to create the fnOS storage pool |

Notes:

1. Partition names must be exactly `fnos_root` and `fnos_vol`.
2. `fnos_root` must already be ext4; the installer will not format it.
3. `fnos_vol` is never formatted or written by the installer; existing data is preserved.
4. Back up important data first; the target slot boot and `fnos_root` will be overwritten.
5. The PC must see the phone over ADB in TWRP, with only one phone connected.

---

## 2. Flashing Steps

1. Boot the phone into **TWRP Recovery** and connect USB.
2. Extract the flash package and double-click **`安装飞牛.bat`** (runs `安装飞牛.ps1`).
3. Confirm prerequisites. The script verifies payload SHA256, ADB connection, device model `alioth`, ext4 `fnos_root`, and size ≥ 12 GiB.
4. Choose slot **A** or **B** and enter the same slot again to confirm.
5. Type uppercase **`YES`** to start.
6. The installer backs up the target slot boot image to `backup\<timestamp>\boot_A.before.img` or `boot_B.before.img` and saves partition information.
7. About 2.8 GiB of `payload\fnos-rootfs.tar.gz` is streamed over USB into `fnos_root`; after success, `payload\boot-fnos-generic.img` is written to `boot_a` or `boot_b`.
8. Reboot the phone.

> Do not unplug USB while rootfs is streaming. If rootfs restore fails, boot is not touched. If boot writing fails, restore `boot_X.before.img` from the backup.

---

## 3. Booting

- **Slot A**: normal power-on usually boots fnOS. If it still enters Android, check the active slot.
- **Slot B**: normal power-on may not load slot B. Power off, then hold **Volume Up + Power** to boot fnOS through Recovery. Use the same combo if it stops at fastboot.
- First boot takes roughly 30 seconds to a few minutes. It generates a unique `device_id`/`machine_id`, SSH host keys and initializes modem data from the **phone's own partitions**; it also enables zram, power/UPS, thermal guard, desktop gate/control-panel services, console header, four-carrier APNs, app-center permission guards and QNN/AI services.
- **Touch desktop boot (V3.2.0 / V3.0.0 / V2.3.2)**: default `/etc/k40-desktop/boot-mode=combo` keeps tty1 on the fnOS logo + IP/status screen. While the screen is on, press **Volume Up, Volume Up, Volume Down, Volume Down** within 3 seconds to start the touch desktop. Switch between `combo`, `auto` and `off` in desktop Settings → 桌面启动, the K40 Web control panel, or with `k40-desktop-mode set combo|auto|off`. No personal lock password is shipped; set one in desktop settings if needed.
- In fnOS Web UI, create a storage pool using the `fnos_vol` disk/partition. Once the pool exists, `k40-assemble-md.service` assembles the md array by `PARTLABEL=fnos_vol`.

---

## 4. Package Contents

### Boot image `payload/boot-fnos-generic.img`

- Linux **7.2.2-alioth #16** kernel and generic initramfs (carries #46 charger re-enable node and UPS charge hysteresis, #47 QRTR log downgrade/task stats/USB network drivers, #48 FT8756 touch driver fix; #16 builds `gpio-shared-proxy` in and keeps the `speaker-amp` GPIO reset, fixing Arch Linux audio).
- Initramfs locates root by GPT `PARTLABEL=fnos_root`; no hard-coded `/dev/sda36`.
- Hides the secondary Android UFS LUN so fnOS storage management does not auto-mount Android partitions.
- Keeps a USB NCM/ACM rescue shell.
- Includes tested Venus V4L2 video codec, Adreno 650/GMU, ath11k Wi-Fi, Bluetooth, audio/touch, fast charging, SDX55M modem, fnOS lockless md bitmap compatibility and Photos permission fixes.

### Rootfs `payload/fnos-rootfs.tar.gz` (about 3.6 GB gzip / 7.0 GB extracted)

Privacy-cleaned fnOS system snapshot from the current K40 (no `/vol1` personal files, photos or app data), with all patches built in:

- `/lib/modules/7.2.2-alioth/`: complete kernel modules (venus, md-mod, MHI/ESOC/rmtfs/qcom, Wi-Fi/Bluetooth/GPU/audio, etc.).
- `/lib/firmware/`: Adreno 650, all SDX55M firmware images, ath11k/QCA6390, Bluetooth/audio/DSP firmware.
- Built-in services: cellular/5G self-heal, MHI, USB networking, SSH, GPU transcoding, Photos permissions, timezone, boot optimizations.
- Built-in V2.1.0 patches: power key, CPU/GPU/RAM display, UPS charge limits/direct supply, console header, app-center permission and Photos ACL guards, FN Connect fix + unique device ID, four-carrier APNs, zram swap, Chromium, QNN/AI face pipeline.
- New in V2.2.0: K40 Control Panel with quick toggles and confirmations, NUT UPS (`qcom-battery`) registration, UPS policy with ±2% hold, low-battery shutdown and power-restore recovery hooks, weighted multi-sensor thermal guard, USB Type-C network/OTG manager with rollback and boot restore, default 20% brightness and 1–100% control, mobile network/traffic/SMS panel with SMS limitation notice, unified external-storage permissions and automatic SMB shares, config backup/restore (7 auto backups + 3 pre-restore snapshots) and fnOS upgrade guard, systemd watchdog (`/dev/watchdog0`, 30 s) and abnormal reboot log.
- New in V2.3.2: K40 touch desktop suite (Weston + Chromium kiosk on tty1, app grid, recents, themes, settings, toggleable home chips with local IP, offline-pinyin 26-key CN/EN keyboard, pattern/6-digit PIN lock screen, `combo`/`auto`/`off` boot gate), DRM DPMS screen-off with `off_seq` pre-lock event and desktop-mode DRM release, Linux #44 PM8150B charger fix and NUT 15 s debounce + 3-point median filtering, control-panel AI acceleration/system monitor/diagnostics export/scheduler/notification center pages, CPU/GPU-only performance modes, UPS rule sync, `X-K40-Action-Token` auth on all POST actions, K40 logrotate and `upowerd` log filter, native `ssh.service` port-22 fix, USB-only SMB/storage filtering and `www-patch` auto-restore.
- New in V3.2.0: kernel #16 built-in GPIO proxy fixes Arch Linux audio; System Status adds full Wi-Fi and mobile-network panels; 1.2 s Control Center long-press jump; unified CPU/GPU status; screenshot/recording floating bar draggable anywhere (pause/resume/stop), 1 s silent screenshot and 3 s record countdown; audio route init +6 dB; HEVC compatible transcode cache and Photos/Media/fnOS playback fixes; IME bridge for all child frames; 5V/2A 10W charger fix; thermal weights CPU 20%/GPU 20% and weighted thresholds 50/58/66°C with single-module thresholds lowered 5°C; 7-day transcode cache cleanup timer; app-center nperm shim and sudoers; rootfs re-extracted and cleaned from the 2026-12-30 device, generic boot repacked with #16 kernel.
- New in V3.0.0: Weston on Mesa/freedreno GPU rendering + Chromium ANGLE GL/GPU rasterization/zero-copy, `repaint-window=1ms`/`Nice=-10`, **90/120 Hz** refresh setting, camera-cutout alignment, GPU usage sampler; 16-icon home grid, app drawer/global search, icon/Dock drag sorting and lock, Dock power button, **bottom navigation order setting**, upgraded control center; Notes, Clock/Calendar (lunar calendar), Calculator, Clipboard, Transfer, Screenshot/Screen recording apps; split-screen, browser improvements, virtual keyboard/IME bridge, terminal keyboard fix, notification center delete/clear, readability polish; polling/cache/log/backup cleanup; rootfs re-extracted and cleaned from the 2026-12-28 device, generic boot repacked with #48 kernel, all app binaries and generic defaults retained.
- Cleaned: original Wi-Fi profiles/passwords, NetworkManager state, DDNS-GO/fygo-browser/Xunlei, FN Connect certificates/domains, trim license, SSH host keys, old device/machine IDs, Photos/media/PostgreSQL data, personal Samba shares, K40 panel backup records and SMS/traffic/thermal/UPS state, desktop Chromium profiles/lock passwords, all temporary `k40-battery-audit-*` monitor scripts/services/data, QNN experiment libraries and test samples, logs/caches. Generic defaults remain (brightness 20%, charge 70–80%, thermal policy, auto SMB, mobile guard with empty Webhook, desktop boot-mode combo).
- On first boot, identity files, SSH keys and `/var/lib/rmtfs` are regenerated from the local device.

### Installer tools

- `tools/adb.exe` and DLLs.
- `tools/arm64/busybox`, `precheck.sh`, `restore_rootfs.sh`, `write_boot.sh`.

---

## 5. Networking & Login After Install

- USB networking: `usb0` is `172.16.42.1/24` for rescue/direct PC access.
- LAN access: use the phone's current LAN IP on ports `5666`/`5667`.
- Default account: `admin`, default password: `admin1234567891011`. Change it after first login.
- Original Wi-Fi profiles are not included; connect your own Wi-Fi after boot.
- Cellular: the rootfs ships **no IMEI/EFS**. On first boot `k40-rmtfs-seed.service` copies this phone's `modemst1/modemst2/fsg/fsc/mdm1m9kefs1/2/3` partitions into `/var/lib/rmtfs`, preserving its own IMEI and calibration. MHI enumeration may take 20–90 seconds; check the SIM and reboot if service still does not appear.
- fnOS license and machine-id were reset and are regenerated on first boot. If activation/login is requested, follow the on-screen instructions.

---

## 6. Companion Patch BAT

After booting fnOS, run **`K40-fnOS-allinone-fixes.bat`** on a Windows PC in the same LAN:

- Enter K40 IP and username (default `admin`), then the password when prompted.
- The script fetches the SSH host key fingerprint automatically, connects, elevates with `sudo`, and installs patches.
- Features: single-click screen on/off, 3 s hold shutdown, 5 min auto screen-off; CPU/GPU model, architecture, core count and RAM specs/speed; process/service list fix; UPS charge limits and low-battery notification with 2-minute auto shutdown; USB direct supply (threshold = charge max); sidebar battery/UPS/power card.
- Backups are stored on the phone at `/var/backups/k40-allinone/<timestamp>/`.
- **Re-run the BAT after fnOS major upgrades**, which may overwrite patches.

---

## 7. Backup & Rollback

Each install saves under `backup\<timestamp>\`:

- `boot_A.before.img` or `boot_B.before.img`
- `partitions.txt`
- `sda-gpt-head.bin` (if readable)

To recover from boot failure, write the backup boot image back in TWRP, or rerun the installer with the other slot. To switch back to Android (e.g. only slot B was flashed with fnOS while slot A still holds Android), boot to fastboot and run:

```bash
fastboot --set-active=a
fastboot reboot
```

---

## 8. Limitations & Warnings

1. No automatic partitioning, resizing, formatting or `/vol1` data migration.
2. Only for K40/alioth; do not flash other devices.
3. Slot B boot depends on the Recovery key combo; normal boot may land in fastboot.
4. Cellular/5G may require wait/self-heal or a reboot in some regions.
5. Watch thermals and battery safety when using a phone as an always-on NAS; enable charge limit/USB direct supply and keep backups.
6. Process disk read/write showing 0/- is a kernel limitation; CPU/GPU frequencies and power vary with temperature.
7. The package contains no one's personal files. Never publish your own EFS/modem backup, Wi-Fi password or SSH private key.
8. Change the default password and check fnOS activation after first boot.
9. Battery/UPS audit scripts (`k40-battery-audit-*`) are not included in V3.2.0; deploy them separately only when needed.
10. V1.0.0, V2.1.0, V2.2.0, V2.3.2 and V3.0.0 Releases and assets remain unchanged; V3.2.0 is a cleaned generic update based on the 2026-12-30 real-device snapshot and Linux 7.2.2-alioth #16.