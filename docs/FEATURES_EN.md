# Features & Patch Details

This document describes the underlying flash-package support and everything installed by `K40-fnOS-allinone-fixes.bat`, including file locations and caveats.

> **New in V3.2.0 (vs. V3.1.0, latest)**: kernel #16 integrates the Issue #5 writeback fixes (jbd2 checkpoint, ufshcd, md-llbitmap) and restores USB OTG role switching; four cameras IMX582/S5K3T2/S5K5E9/IMX355 with DW9800 autofocus and a desktop Camera app (libcamera soft ISP, persistent streaming, live preview/four-lens switching/autofocus); desktop Phone/SMS apps, two-way call audio (`k40-voice-audio` + q6voice/CS-Voice + `k40_imsd.py` IMS bearer); dual-channel GPS (`/location` JSON + `k40-gps-bridge` → gpsd); NFC (NXP SN100T) and ambient-light/rotation sensors; hardened Venus transcoding `k40-venc-fix.so` v2; `nmbd` boot-timeout fix; third-party apps retained with cleared data and self-contained under `/usr/local/apps/@app*`. See [V3.2.0 release notes](V3.2.0-RELEASE.md) and [implementation guide](V3.2.0-IMPLEMENTATION.md).
>
> **New in V3.1.0 (vs. V3.0.0, historical)**: kernel upgraded to Linux 7.2.2-alioth #49 (`gpio-shared-proxy` built in, `speaker-amp` GPIO reset preserved, fixing Arch Linux audio); full Wi-Fi/mobile-network panels in System Status and 1.2 s Control Center long-press jump; unified CPU/GPU status with usage and integer temperature; translucent screenshot/recording floating bar with 1 s/3 s timing; audio route init and +6 dB gain; HEVC compatible transcoding cache and playback fixes for Photos/Media/fnOS apps; input-method bridge for all child frames; 5V/2A 10W charger fix; thermal weights/thresholds; 7-day transcode cache cleanup, app-center nperm shim and sudoers. See [V3.1.0 release notes](V3.1.0-RELEASE.md) for all 30 items and the #49 kernel source archive.
>
> **New in V3.0.0 (vs. V2.3.2, historical)**: kernels up to Linux 7.2.2-alioth #48 (#46 charger re-enable and UPS hysteresis, #47 logging/performance stats and USB network driver extensions, #48 FT8756 touch fix); GPU-rendered desktop with 90/120 Hz; new Notes, Clock/Calendar (lunar calendar), Calculator, Clipboard, Transfer, Screenshot/Screen recording apps, improved browser, virtual keyboard/IME bridge, terminal keyboard fix, notification center and bottom navigation order setting; reduced polling, log/backup cleanup and a remade real-device image. See [V3.0.0 release notes](V3.0.0-RELEASE.md) for all 39 items and the #48 kernel source archive.
>
> **New in V2.3.2 (vs. V2.2.0, historical)**: K40 touch desktop suite with volume-key boot gate, DRM DPMS screen-off and desktop-mode handoff in `k40-powerkey`, Linux 7.2.2-alioth #44 fixing the PM8150B charger overriding the userspace FCC limit, NUT charger-status debounce and 3-point median filtering, control-panel AI/monitor/scheduler/notification/perf/UPS-sync pages, `X-K40-Action-Token` auth, native `ssh.service` fix, USB-only SMB filtering and `www-patch` auto-restore. See [V2.3.2 release notes](V2.3.2-RELEASE.md) for details.
>
> **New in V2.2.0 (vs. V2.1.0, historical)**: unified K40 Control Panel, NUT UPS fix with charging ±2% hold policy, weighted multi-sensor thermal guard, USB Type-C network/OTG mode manager (status check, rollback, boot restore), screen and 1–100% brightness control (default 20%), mobile network / traffic / SMS limitation notice, unified external-storage permissions and automatic SMB, backup/restore (7 auto backups + 3 pre-restore snapshots) and fnOS upgrade guard, systemd watchdog, abnormal reboot log, power-restore service recovery, and real-device snapshot privacy cleanup. See [V2.2.0 release notes](V2.2.0-RELEASE.md) for details.

---

## 1. Base System & Linux Support

### Kernel and boot

- Kernel: `Linux 7.2.2-alioth #16` (#16 builds on #49 and integrates Issue #5 writeback fixes: jbd2 checkpoint `nr_to_scan` scanning, ufshcd `TASK_UNINTERRUPTIBLE` before waiting, md-llbitmap timeout `wake_up()`; DTS restores USB OTG `dr_mode="otg"; usb-role-switch` and syncs camera/sensor/NFC nodes; inherits #46 charger re-enable node and UPS hysteresis, #47 QRTR log downgrade/task stats/USB network extensions, #48 FT8756 touch fix, #49 `CONFIG_GPIO_SHARED_PROXY=y` built-in GPIO proxy and `speaker-amp@40/41` `reset-gpios = <&tlmm 114 GPIO_ACTIVE_HIGH>`).
- Generic initramfs (`tools/init_fnos_generic.sh`):
  - Locates the fnOS root partition by GPT `PARTLABEL=fnos_root`, falling back to scanning ext4 partitions with fnOS markers.
  - Removes the Android secondary UFS LUN (`sde`) at boot so fnOS storage management does not auto-mount Android partitions.
  - Provides a USB NCM/ACM rescue shell; mount failures do not reboot silently.

### Kernel modules and firmware

| Module / component | Purpose |
|---|---|
| `md-mod.ko` | Compatible with fnOS lockless bitmap version word; fixes 126 s storage-pool wait |
| `venus-core/dec/enc.ko` | Venus V4L2 hardware video encode/decode for fnOS GPU transcoding |
| Adreno 650 / GMU | `a650_gmu.bin`, `a650_sqe.fw`, etc. |
| ath11k / QCA6390 | Wi-Fi and Bluetooth firmware/drivers |
| MHI / ESOC / mhi_wwan / rmtfs | SDX55M modem bring-up, remote EFS, QMI channels |
| Audio / touch / fast charging / USB | Daily use and USB networking |
| Cameras (CAMSS/CCI/CSIPHY + IMX582/DW9800/S5K3T2/S5K5E9/IMX355) | Four-camera capture, VCM autofocus and libcamera soft-ISP preview |
| NFC (nxp-nci / nxp-nci_i2c / nci) | NXP SN100T NCI controller (i2c-0 @ 0x28) |

### fnOS services

- `k40-assemble-md.service`: find and assemble md array by `PARTLABEL=fnos_vol`; safely skips blank partitions.
- `k40-wait-mhi.service/timer` + `k40-wait-mhi.sh`: wait for `mhi1_QMI` before starting/restarting ModemManager.
- Cellular: `k40-modem-mode.service`, `k40-cell-watch.service`, `k40-data-save/restore.service`, `k40-data`, `k40-apn-setup.sh`, `k40-uim-provision.service`, `k40-mobile-web.service`, ModemManager drop-in, `mdm-helper-native.service`, `pm-service-native.service`, `mhi-efs-sync.service`, `tqftpserv-sdx55.service`, `rmtfs.service`.
- Also: GPU transcoding config, Photos write-permission fix, clean `/etc/fstab`, timezone and boot optimizations.

### First-boot initialization after privacy cleaning

The image ships no personal identifiers from the build device; these services fill in device-local data on first boot:

| Service / script | Purpose |
|---|---|
| `k40-rmtfs-seed.service` → `/usr/local/bin/k40-rmtfs-seed.sh` | If `/var/lib/rmtfs` is empty, copies this phone's `modemst1/modemst2/fsg/fsc/mdm1m9kefs1/2/3` partitions from `/dev/disk/by-partlabel/` into `/var/lib/rmtfs/{modemst1,modemst2,fsg,fsc,efs1,efs2,efs3}.bin`; exits immediately when already populated |
| `k40-ssh-keygen.service` | Runs `ssh-keygen -A` on first boot to generate fresh SSH host keys |
| `mhi-efs-sync.service` (pre-existing) | Syncs this phone's modem EFS from the MHI EFS channel instead of shipping a prebuilt copy |

Removed from rootfs: original Wi-Fi profiles/passwords, SSH `authorized_keys`, NetworkManager state, old machine-id, fnOS license file, Photos DB, logs/caches, app data and old build backups.

---

## 2. All-in-One BAT Flow

`K40-fnOS-allinone-fixes.bat` is a self-extracting batch file (GBK encoding for Chinese Windows CMD):

1. Prompts for K40 fnOS LAN IP and validates it.
2. Prompts for username, default `admin` on empty input.
3. Extracts embedded components to `%TEMP%\K40-fnos-allinone-*`.
4. Fetches the target's SSH host key fingerprint with Windows `ssh-keyscan` + `ssh-keygen`.
5. Reads the SSH password without echo via `prompt.ps1` into a temporary file.
6. Connects with `plink.exe` (PuTTY 0.85) using `-hostkey` and `-pwfile`.
7. Uploads components to `/tmp/k40-allinone-install`.
8. Elevates via `sudo -S` and runs `k40-allinone-install.sh`.
9. Prints the install log and deletes temporary files including the password file.

> No device SSH host key is hard-coded. The fingerprint is read dynamically, so the BAT still works after reflashing creates new host keys.

---

## 3. Power Key & Auto Screen-Off

Files: `k40-powerkey` (`/usr/local/bin/k40-powerkey`), `k40-powerkey.service`, `99-k40-powerkey.conf` (`/etc/systemd/logind.conf.d/`).

| Action | Behavior |
|---|---|
| Single click | Toggle screen on/off |
| Hold ≥ 3 seconds | Shut down |
| Screen on for 5 minutes | Auto screen off |

- Managed by systemd with boot autostart; logind configuration avoids conflicting with default power-key handling.
- V2.3.2: screen-off uses DRM `DPMS=Off` before backlight off, and screen-on sets `DPMS=On` before restoring backlight, falling back to backlight/`fb_blank` if DRM fails. Control is consolidated on `/run/k40-powerkey/control.sock`; default 20% brightness is initialized and saved to `/run/k40-powerkey/brightness`. Every on→off transition increments `off_seq` in `/run/k40-powerkey/off_event` for desktop pre-locking. In desktop mode (`/run/k40-desktop.active`) it releases DRM to Weston, controls only the backlight and disables its own auto screen-off.
- The installer reloads logind and restarts the service, then prints `k40-powerkey status`; the V2 status includes `dpms_state`, `connector_id`, `off_seq` and `desktop_mode`.

---

## 4. CPU / GPU / RAM Information

Shows CPU model, architecture and core count; GPU model, architecture and cores; RAM capacity, type and frequency.

Implementation:

- `Setting-k40hw.js` → `/usr/trim/www/assets/Setting-k40hw.js`
- `index-D1auxRov.js` → `/usr/trim/www/assets/index-D1auxRov.js` (also contains the sidebar battery card and UPS API hooks)
- nginx serves assets under `location ^~ /k40-assets/` with `Cache-Control: no-store` to bypass old caches; `preload-helper-DgFuoWHe.js` and `index.html` are patched accordingly.
- `server.py` exposes `/k40-mobile-api/ups-config` and related endpoints.

> Frontend asset hashes can change across fnOS versions. The current patch is verified on fnOS 1.2.1011; major upgrades may require updating the patch before rerunning the BAT.

---

## 5. Resource Manager Process/Service List Fix

### Cause

On this K40 kernel environment `/proc/<pid>/io` is unavailable; fnOS `resmon_service` throws while reading process IO, leaving the process/service list empty or erroring.

### Fix

`k40-allinone-install.sh` patches the entry of `ParseProcIOSpeed` in `/usr/trim/bin/resmon_service` at offset `0x105ae0` to:

```asm
mov w0, #0
ret
```

It validates original bytes before patching, skips if already patched, and aborts without modifying the file on unexpected bytes.

### Known behavior

- Process list works again.
- The “disk read/write” column shows `0`/`-`; this is a kernel limitation, not a failed patch.

---

## 6. UPS Charge Limits, Low-Battery Shutdown & USB Direct Supply

### Location

fnOS → **Settings → Power & Hardware → UPS**:

- New **charge lower / upper limit** percentages.
- When shutdown wait mode is “until battery low”, a percentage input box is shown.
- New **USB direct supply threshold** toggle; it is tied to the charge upper limit to avoid conflicts.

### Charge limits

- `chargeMin`: charging is allowed when battery is below this value and charger is connected.
- `chargeMax`: charging stops at this value to avoid long-term full charge.
- Keep `chargeMin < chargeMax`. Setting them equal leaves no hysteresis and can cause frequent toggling near the threshold.
- Stored in `/var/lib/k40/ups-policy.json`; defaults:

```json
{"chargeMin":20,"chargeMax":100,"lowBattPercent":20,"upsEnabled":false,"shutdownPolicyType":"LOWBATT","shutdownPolicyOnBattValue":1,"usbDirectSupply":false}
```

### Low-battery notification and shutdown

With UPS policy enabled and shutdown policy `LOWBATT`:

1. Battery drops below `lowBattPercent`.
2. System notification: **“电量低于设定值，将于2min后自动关机”**.
3. A 2-minute countdown starts.
4. System shuts down after 2 minutes (if charging resumes or battery rises, the policy may cancel shutdown; actual behavior follows `/usr/local/bin/k40-ups-policy`).

### USB direct supply

- When `usbDirectSupply=true` and battery reaches the charge limit (same as direct-supply threshold), the policy enters USB direct supply:
  - USB input carries the system load;
  - battery stays nearly idle (no significant charging/discharging), avoiding repeated cycling.
- Control is based on charger `FCC=500mA`, dynamic `ICL` (about 200mA–3A) and EMA smoothing; see `/usr/local/bin/k40-ups-policy` for the implementation.
- Changing the charge limit updates the direct-supply threshold; the UI avoids conflicts with charge limits.

### Right sidebar

- New battery card: battery percentage, current UPS rule, and power connection state.
- Run-status card enlarged; CPU/RAM/GPU rings spaced out.
- Storage read/write card made more compact.
- Data comes from `server.py` `/k40-mobile-api/ups-config` and existing fnOS endpoints.

---

## 7. Fixed Console Header (logo / login IP) with Scrolling Logs

### Problem

When the K40 runs as a NAS, kernel and systemd logs continuously scroll on the physical console (tty1), pushing the fnOS logo, login IP and Web UI address off-screen.

### Implementation

- `/usr/local/bin/k40-console-header`: Python daemon that parses `/etc/issue` for the logo, OS version, hostname, IPv4 addresses and Web UI port, then pins a header at the top of tty1.
- `/etc/systemd/system/k40-console-header.service`: systemd service, enabled at boot, `Before=getty@tty1.service`.
- `/etc/systemd/system/getty@tty1.service.d/10-k40-header.conf`: adds `Wants/After=k40-console-header.service` and sets `TTYReset=no`, `TTYVHangup=no`, `TTYVTDisallocate=no`.
- The installer adds `-i` to the `agetty` command in the existing `getty@tty1.service.d/override.conf` (skipped if already present) so getty does not clear the screen on start. The original file is backed up under `/var/backups/k40-allinone/<timestamp>/`.

### Rendering and refresh behavior

- The fixed header is about 14 lines: fnOS logo, OS version, hostname, all IPv4 lines, `Web UI: http://<primary-ip>:<port>`, and a `K40 SYSTEM LOG` separator.
- DECSTBM sets the scroll region from line `h+1` to the bottom, so system logs only scroll below the header.
- `/dev/vcsa1` is checked to detect if the header is still intact; every 1.5 s the script checks `/etc/issue` and console size, redrawing after IP changes.
- `printk` console loglevel is temporarily lowered while redrawing so kernel logs do not interrupt drawing, then restored.
- Colors: cyan logo, white system info, green IP, yellow Web UI, blue separator.

### Verification and notes

- Status: `systemctl status k40-console-header.service`; logs: `journalctl -u k40-console-header -n 50`.
- Requires tty1 and `/dev/vcsa1`; affects only the physical console, not SSH or the Web UI.
- If a fnOS upgrade overwrites getty configuration, rerun the BAT. If the login prompt still clears the screen, check for `agetty -i` in `override.conf` and that `10-k40-header.conf` exists.

---

## 8. App-Center Package Directory Permission Fixer (DDNS-GO etc.)

### Symptom and cause

Installing DDNS-GO 6.18.3 from App Center repeatedly failed with:

```text
fork/exec /vol1/appcenter-downloads/DDNS-GO-6.18.3-tpk/cmd/install_init: permission denied
```

Error code 10237; the UI may only show “script failed for unknown reason”. The package's `config/privilege` declares `"run-as": "package"`, so `install_init` runs as the `DDNS-GO` user. After extraction, the outer package directory can end up with mode `644` (no `x` bit), and `/vol1/appcenter-downloads` may be `750 root:root` or otherwise lack other-execute permission, preventing the app user from entering the directory. Not every app triggers this; it depends on package directory permissions and `run-as: package`.

### Fix

- `/usr/local/bin/k40-appcenter-permfix`: Python daemon using ctypes libc inotify to watch `/vol1/appcenter-downloads`.
- Targets:
  - `/vol1/appcenter-downloads/*-tpk` (all package directories, not only DDNS-GO);
  - `/vol1/@appcenter/DDNS-GO`, `/vol1/@appdata/DDNS-GO`, `/vol1/@appmeta/DDNS-GO`;
  - `/vol1/@appshare` and `/vol1/@appshare/fnosBrowser` (fixes fygo-browser errors “cannot create browser data or download directory”).
- Adds missing execute bits to directories (`mode | 0o111`, e.g. `644 → 755`), makes `server/ddns-go-*` executable, and ensures `/vol1/appcenter-downloads` has other-execute permission (`711/751`).
- Event-driven via inotify with a 1-second fallback scan; new/extracted directories are fixed quickly and idle CPU usage is low.
- `/etc/systemd/system/k40-appcenter-permfix.service`: enabled at boot and restarted automatically on failure.

### Verification

```bash
systemctl status k40-appcenter-permfix.service
journalctl -u k40-appcenter-permfix -n 50 --no-pager
```

Manually setting a test directory to `644` should be restored to `755` within about a second. After the fix, installing DDNS-GO from App Center succeeds; it listens on port `9876` by default.

### Notes

- The fixer only adds missing permission bits; it does not change ownership or touch user data.
- Default paths assume the storage pool is mounted at `/vol1`; adjust `BASE` and `TARGET_GLOBS` in the script if your pool is elsewhere.
- It addresses failures caused by missing `x` bits. For SELinux, read-only mounts, full disks or other errors, check `journalctl` and App Center logs.
- Apps such as `fygo-browser` also keep browser data/download directories under `/vol1/@appshare/fnosBrowser`; `trimacl` can reset it to a mode without execute permission. The fixer restores it automatically, so manual `chmod` is not required.

---

## 9. FN Connect Fix (Ngx 100000101 & Unique Device ID)

### Symptoms

- After enabling FN Connect, the system notifies `FN Connect断连，原因：FN Gateway Issue 100000101`.
- `/usr/trim/logs/network_service.log` shows `Ngx status: 100000101`, followed by `pxy client nas gateway not security, quit`.
- After fixing the gateway check, `pxy.info.log` may show `Got Account Unbind, Message`, `trim-connect` logs `pxy client quit code: 23` / `account auth failed`, and `accountsrv` reports `check status code: 401, msg: Access token invalid` — the FN account and remote access are kicked within minutes.

### Causes

1. **nginx mount-namespace isolation**: `trim_nginx.service` defaults to `PrivateTmp=true`, putting nginx in a separate mount namespace. `network_service`'s `NgxMonitor::check_port` reads `/proc/<pid>/exe` and compares it exactly with `/usr/trim/nginx/sbin/nginx`; it sees `/mnt/arch/var/lib/fnos/rootfs/usr/trim/nginx/sbin/nginx`, fails validation and writes `Ngx status: 100000101`.
2. **Duplicate image device ID**: every K40 flashed with the same image shares the hard-coded `/etc/device_id` (`be518d480b214e8a8d101bbd85ae1fe1`). trim derives `/usr/trim/etc/machine_id` from it (32-hex device ID + 8-hex suffix), and pxy's run id is derived from machine_id. When multiple devices share that ID, the FN cloud can treat it as a device conflict and send `Got Account Unbind`, invalidating the account token.

### Fix

- Adds `/etc/systemd/system/trim_nginx.service.d/20-k40-shared-tmp.conf`:

  ```ini
  [Service]
  PrivateTmp=false
  ```

  The installer restarts `trim_nginx` only when the drop-in changes or nginx is inactive, then verifies `PrivateTmp=no`, service state and that `/proc/<pid>/exe` points to `/usr/trim/nginx/sbin/nginx`.
- Adds `k40-fn-identity-fix.py` (uploaded with the BAT and executed from `/tmp/k40-allinone-install`):
  - If `/etc/device_id` is missing, not 32 hex characters, or still the legacy `be518d480b214e8a8d101bbd85ae1fe1`, it generates a new unique 32-hex ID with `secrets.token_hex(16)`;
  - Any other valid unique ID is preserved and never rotated on repeated BAT runs;
  - `/usr/trim/etc/machine_id` is synchronized to `current device_id + existing 8-hex suffix` (a random 8-hex suffix is generated if missing/invalid);
  - Because machine_id is normally immutable (`chattr +i`), the script clears the attribute, writes the file, then restores `0644`, `root:root` and `chattr +i`;
  - `accountsrv` and `trim_connect` are restarted only when an ID actually changed; otherwise they are left untouched.

### Upgrade & re-run behavior

- Upgrading from an old image/old BAT: the first run rotates both IDs and restarts `accountsrv`/`trim_connect`; sign out and sign back into the FN page once so the cloud binds the new machine_id.
- Re-running the new BAT: when both IDs are already valid and consistent, nothing is changed and account/FN services are not restarted.
- Original files are backed up under `/var/backups/k40-allinone/<timestamp>/` (including `/etc/device_id`, `/usr/trim/etc/machine_id` and nginx/modem drop-ins).

### Verification

```bash
systemctl show -p PrivateTmp --value trim_nginx   # must be no
cat /etc/device_id
cat /usr/trim/etc/machine_id                       # first 32 chars must equal device_id
tail -n 20 /var/log/trim-connect/pxy.info.log      # run id starts with the new device_id
journalctl -u trim_nginx -n 20 --no-pager
```

### Notes

- Never clone `/etc/device_id` or `/usr/trim/etc/machine_id` between devices; each device must be unique.
- If the old account still caches the previous binding, sign out of FN and sign in again; restarting services alone does not refresh the browser session.
- These fixes address FN gateway security validation and duplicate-ID unbind/401 only; they do not fix upstream network outages or fnOS account-server incidents.

---

## 10. Cellular 5G Fast Self-Heal (30-Second Threshold)

### Symptom

K40 occasionally loses Internet a few minutes after connecting through the ported SDX55 modem. `pxy.info.log` reports `network is unreachable`, and the FN page appears offline, although the cloud did not send an unbind.

### Cause

- After a 5G NR registration rejection or 5G cell disappearance, the modem can get stuck in `state=4 (roaming)`, `tech=0 (none)` and fail to fall back to LTE.
- ModemManager logs show `3GPP registration state changed (home -> idle)`, then bearer disconnection and an `idle/denied` loop; kernel logs show no modem crash or MHI reset, confirming a NAS registration/fallback stall rather than dead hardware.
- The original `k40-modem-mode.service` waited 120 seconds before forcing recovery, so every stall caused a ~2-minute outage that looked like FN being kicked.

### Fix

- Adds `/etc/systemd/system/k40-modem-mode.service.d/10-k40-fast-recover.conf`:

  ```ini
  [Service]
  Environment=K40_MODE_BAD=30
  ```

- Shortens the "abnormal for N seconds before forcing LTE" threshold from 120 s to 30 s. The script forces LTE first, writes `lte+5gnr` back after registration recovers, and if 5G drops again it locks LTE for the rest of the boot to keep the network usable.
- If `k40-modem-mode.service` is absent, the installer only keeps the drop-in and prints SKIP; on repeated runs an unchanged drop-in does not restart the service.

### Verification

```bash
systemctl show -p Environment --value k40-modem-mode   # should contain K40_MODE_BAD=30
journalctl -t k40-modem-mode.sh -n 30 --no-pager
mmcli -m any | grep -E 'state:|access tech|signal quality'
```

### Notes

- This reduces recovery time only; it cannot change weak 5G NR coverage or carrier NR registration rejections.
- If 5G repeatedly stalls, lock LTE only — FN remote access, DDNS and IPv6 all work normally on LTE.

---

## 11. Installed Files & Backups

| Path | Description |
|---|---|
| `/usr/local/bin/k40-powerkey` | Power-key daemon |
| `/etc/systemd/system/k40-powerkey.service` | Power-key service |
| `/etc/systemd/logind.conf.d/99-k40-powerkey.conf` | logind power-key config |
| `/usr/trim/www/assets/Setting-k40hw.js` | CPU/GPU/RAM display patch |
| `/usr/trim/www/assets/index-D1auxRov.js` | Frontend & sidebar battery patch |
| `/usr/trim/www/assets/preload-helper-DgFuoWHe.js` | Preload path patch |
| `/usr/trim/bin/resmon_service` | Process-list patched binary |
| `/usr/local/share/k40-mobile/server.py` | Mobile/UPS API service |
| `/usr/local/bin/k40-ups-policy` | Charging/UPS/direct-supply policy daemon |
| `/etc/systemd/system/k40-ups-policy.service` | Policy service |
| `/var/lib/k40/ups-policy.json` | Current UPS configuration |
| `/usr/local/bin/k40-console-header` | Fixed console header daemon |
| `/etc/systemd/system/k40-console-header.service` | Console header service |
| `/etc/systemd/system/getty@tty1.service.d/10-k40-header.conf` | getty tty1 drop-in |
| `/etc/systemd/system/getty@tty1.service.d/override.conf` | Existing getty tty1 config (patched with `agetty -i`) |
| `/usr/local/bin/k40-appcenter-permfix` | App-center permission fixer daemon (including `/vol1/@appshare/fnosBrowser`) |
| `/etc/systemd/system/k40-appcenter-permfix.service` | App-center permission fixer service |
| `/etc/systemd/system/trim_nginx.service.d/20-k40-shared-tmp.conf` | nginx `PrivateTmp=false` (FN Connect gateway fix) |
| `/usr/trim/etc/machine_id` | Derived from `/etc/device_id`; repaired only if missing or inconsistent |
| `/etc/systemd/system/k40-modem-mode.service.d/10-k40-fast-recover.conf` | 30-second cellular 5G self-heal threshold |

Each run backs up overwritten files to `/var/backups/k40-allinone/<timestamp>/`, including `/etc/device_id`, `/usr/trim/etc/machine_id` and the nginx/modem drop-ins. User data in `/vol1` is never modified, and existing unique device IDs are preserved. Restore individual files from the backup or reflash the package rootfs (losing in-system changes).

---

## 12. Power Draw Reference

Measured on the test K40 (fnOS idle, screen off, USB powered):

- Average USB-input system power: about **2.0–2.4 W** (sampling windows ~2.14–2.24 W).
- System-side load around 2.0 W.
- Raw `pm8150b-charger/current_now` reads about 1/5 of actual input current; uncalibrated readings severely underestimate power.
- Screen on, Wi-Fi traffic, storage I/O and OTG accessories will increase power noticeably. Figures are for reference only.