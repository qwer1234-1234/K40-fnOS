# Limitations & Important Notes

Read this before flashing. This is an unofficial community port, not a product supported by Xiaomi or fnOS.

## V3.2.0 additional notes

- **Cameras**: all four lenses use mainline V4L2/CAMSS + libcamera soft ISP; the preview targets 30 fps and actual frame rate varies with ambient light and browser decode load. The camera is released when leaving the Camera app or after 25 s idle. For a lens issue check `/var/log/k40-cam-stream-<key>.log` and `dmesg`.
- **GPS**: no fix indoors or without satellite visibility is normal; when location is disabled `/location` returns `enabled=false` and gpsd emits no TPV. Third-party apps can use `127.0.0.1:2947` or `/run/gpsd.sock`.
- **Call audio**: voice is handled natively by q6voice/CS-Voice and depends on `k40-voice-audio` running during calls; check `/var/log/k40-voice-audio.log` on failure.
- **Venus transcoding**: do not restart `mediasrv` while a Venus worker still holds `/dev/video14/15`; repeatedly closing/reopening 4K transcode sessions may trigger the firmware watchdog. Prefer a single stream until playback ends, or fall back to `k40-mediasrv-hevcsoft.so`.

---

## 1. Device & Version Compatibility

- **Only for Redmi K40 / K40 5G / POCO F3 / Mi 11X (alioth, Snapdragon 870).**
- Bootloader must be unlocked; TWRP Recovery with ADB is required.
- Tested with fnOS **1.2.1011** and **Linux 7.2.2-alioth #16**.
- Other fnOS versions may change frontend asset names/hashes, service paths or APIs. Re-check compatibility after upgrades and back up first.
- Hardware revisions may differ slightly in display, touch, sensors or RF calibration; not every peripheral is guaranteed on every unit.

---

## 2. Partitioning & Flashing Risks

- This package uses **Option 1**: it never creates, resizes or formats partitions.
- Prepare manually:
  - `fnos_root`: ext4, **12 GiB minimum**, ≥ 24 GiB recommended; its contents are erased during installation.
  - `fnos_vol`: for the storage pool; never formatted or written by the installer; blank/unformatted recommended.
- GPT `PARTLABEL` names must match exactly.
- The target slot (`boot_a` or `boot_b`) is overwritten. The installer backs up the original image first, but verify the backup exists.
- Existing contents of `fnos_root` are erased; `/vol1` user data is not migrated automatically.
- Do not unplug USB while ~2.8 GiB rootfs streams. A failed restore may require rerunning the installer.
- The installer does not write radio partitions, but uses this phone's own modem data. Never overwrite with another device's EFS backup.

---

## 3. Boot Slots & Rollback

- **Slot A**: normal boot usually enters fnOS. If it enters Android, check the active slot.
- **Slot B**: normal power-on may not load slot B. Power off, then hold **Volume Up + Power** to boot via Recovery. Use the same combo if it lands in fastboot.
- **Switch back to Android** (e.g. only slot B flashed while slot A still holds Android):
  1. Reboot to fastboot.
  2. Run `fastboot --set-active=a`.
  3. Run `fastboot reboot`.
- If boot fails, restore `backup\<timestamp>\boot_X.before.img` to the corresponding boot partition in TWRP.
- Avoid overwriting both boot slots at once, or you may lose the Android fallback.

---

## 4. Default Credentials & Privacy

- Default login is public: **`admin` / `admin1234567891011`**. **Change it immediately after first login**, and change the SSH password too.
- The rootfs was cleaned: no original Wi-Fi profiles/passwords, SSH `authorized_keys`, SSH host keys, old machine-id, NetworkManager state, IMEI/EFS/modem calibration, Photos DB, logs or build backups.
- On first boot:
  - `k40-ssh-keygen.service` generates fresh SSH host keys;
  - `k40-rmtfs-seed.service` copies the **phone's own** `modemst1/modemst2/fsg/fsc/mdm1m9kefs1/2/3` partitions into `/var/lib/rmtfs`, preserving its IMEI/calibration;
  - a new machine-id and fnOS license are generated.
- If fnOS requests activation/login, follow the on-screen steps. The old license file was removed to avoid leaking the build device's license.
- Original Wi-Fi profiles are not carried over; connect your own Wi-Fi after boot.
- **Never publish** your EFS/modem backups, IMEI, Wi-Fi password, SSH private keys, `/var/lib/rmtfs` or `mhi-efs` files.
- USB shared NIC `usb0` defaults to `172.16.42.1/24`; change default passwords and limit SSH exposure on untrusted networks.

---

## 5. Feature-Specific Limitations

### Cellular

- MHI enumeration takes roughly 20–90 seconds; “searching/registering” for a while after boot is normal.
- In some regions 5G registration is rejected, or the modem gets stuck without registration after a 5G cell disappears and fails to fall back automatically. The new BAT forces LTE fallback after 30 seconds of abnormal state (120 s in older versions) and locks LTE if 5G drops again after write-back.
- APN profiles are generic `cmnet` / `ctnet` / `3gnet`; special carriers/IoT SIMs may need manual APN settings.
- No SIM, suspended service, unsupported bands or damaged RF calibration cannot be fixed by scripts.

### fnOS upgrades

- Clicking system upgrade in fnOS may overwrite `/usr/trim/www/assets`, nginx config, services and getty configuration, breaking CPU/GPU display, sidebar, UPS, process-list, fixed console header and app-center permission patches.
- Back up config before upgrading and **re-run the BAT afterwards**; if frontend hashes/structure changed, patched files may need an update.
- Upgrades may overwrite `trim_nginx.service.d/20-k40-shared-tmp.conf` or `k40-modem-mode.service.d/10-k40-fast-recover.conf`; re-running the BAT restores them. Do not delete an existing unique `/etc/device_id`/`machine_id`; reruns preserve them.
- Upgrades may also overwrite underlying services such as `k40-assemble-md.service`; rerunning the BAT may not restore all boot services. Consider reflashing rootfs if the storage pool hangs at boot.

### UPS / charging policy

- Charge limits and direct supply depend on K40 kernel power_supply sysfs; readings may vary with kernel/hardware state.
- Keep `chargeMin < chargeMax`; equal values remove hysteresis and may toggle charging frequently.
- The USB direct-supply threshold is tied to the charge upper limit.
- “Direct supply at charge limit” is software-estimated control (FCC=500mA, dynamic ICL range, EMA smoothing); small charge/discharge still occurs with load changes.
- Low-battery notifications rely on fnOS notification service; even if notifications fail, the 2-minute shutdown policy still runs.
- Plugging in a charger or battery rising during the 2-minute countdown may cancel shutdown per policy; check the actual service log.
- Always-plugged NAS use requires care for thermals and battery swelling; this is not a replacement for a real UPS.

### Display & resource manager

- CPU/GPU/RAM details come from sysfs/hardware mapping; some fnOS pages may still show default labels.
- After the process-list fix, the disk read/write column shows `0`/`-` due to missing `/proc/<pid>/io`; this is expected.
- The `resmon_service` binary patch targets offset `0x105ae0` in the tested version. On a different binary the script detects mismatched bytes and aborts safely.

### USB OTG & other hardware

- USB OTG works (keyboards, mice, flash drives); use a powered hub for high-power devices.
- Using OTG and charging at the same time may be limited by USB role/power and alter direct-supply behavior.
- Camera, IR, NFC, fingerprint and miscellaneous sensors are not verified as NAS features and are not guaranteed.

### Fixed console header

- Relies on tty1 and `/dev/vcsa1`; affects only the phone's physical console and is not guaranteed on non-tty1 consoles, serial or graphical environments.
- Requires `agetty` in `getty@tty1.service.d/override.conf` to include `-i`, otherwise the login prompt may clear the screen again. The installer adds it automatically, but fnOS upgrades may reset the file; rerun the BAT.
- The header is parsed from the current `/etc/issue`, keeping up to 7 logo lines and about 14 header lines. If a system version changes the `/etc/issue` format, some fields may disappear and the script may need an update.
- If fnOS changes getty unit structure or console device names, the patch may stop working until adapted and reinstalled.

### App-center package permission fixer

- By default it monitors `/vol1/appcenter-downloads/*-tpk`, the DDNS-GO directories under `/vol1/@appcenter/@appdata/@appmeta`, and `/vol1/@appshare` + `/vol1/@appshare/fnosBrowser`; adjust paths if the pool is not mounted at `/vol1` or apps live elsewhere.
- It only fixes `permission denied` caused by missing `x` bits on directories/executables. It cannot solve read-only mounts, full disks, corrupted files, wrong ownership or SELinux errors.
- Runs in the background with inotify events plus a 1-second fallback scan. CPU usage is usually low, but very large target trees may add overhead.
- It does not replace the app's own installer; incompatible packages or missing dependencies will still fail according to App Center logs.

---

### FN Connect and unique device ID

- `/etc/device_id` and `/usr/trim/etc/machine_id` must be unique per device; never clone them from another device or image. Duplicate IDs cause cloud `Got Account Unbind` and `401` errors.
- The first upgrade from an old image/old BAT generates new IDs and restarts `accountsrv`/`trim_connect`; sign out and sign back into the FN page once. Repeated BAT runs do not rotate them again.
- `/usr/trim/etc/machine_id` is normally immutable; use `sudo chattr -i` before editing and restore `chattr +i` afterwards, otherwise writes fail with `Operation not permitted`.
- `PrivateTmp=false` is the key to fixing `Ngx status: 100000101`; if a fnOS major update recreates `trim_nginx.service.d`, re-run the BAT.
- These fixes do not address upstream broadband/cellular outages, DNS failures or fnOS account-server incidents.

### Cellular 5G self-heal

- The 30-second threshold only shortens the wait before forcing LTE fallback after a stall; it cannot improve weak 5G coverage or bypass carrier NR registration rejection.
- If `state=4/tech=0` occurs again after writing 5G back, `k40-modem-mode` locks LTE for the rest of the current boot; 5G-first is restored after reboot.
- If `k40-modem-mode.service` is not installed, the BAT only installs the drop-in and skips restart without affecting other services.
- For the most stable FN remote access, lock LTE only; IPv6, DDNS and FN Connect all work normally on LTE.

---

## 6. Power & Thermals

- In the test setup (fnOS idle, screen off, USB powered), average USB-input power was **2.0–2.4 W** (about 2.14–2.24 W).
- `pm8150b-charger/current_now` reads roughly 1/5 of actual input current; uncalibrated readings severely underestimate power.
- Screen on, Wi-Fi traffic, storage I/O, GPU transcoding and OTG accessories significantly increase power and heat.
- A phone has no active cooling and throttles under sustained load. Figures are observations, not guarantees.

---

## 7. Split Release & Verification

- The full package exceeds GitHub's 2 GiB per-file limit, so Releases contain `K40-fnOS-flashpkg.zip.001` and `.002`.
- Merge before extracting:
  ```bat
  copy /b K40-fnOS-flashpkg.zip.001 + K40-fnOS-flashpkg.zip.002 K40-fnOS-flashpkg.zip
  ```
- The installer verifies SHA256 of `fnos-rootfs.tar.gz` and `boot-fnos-generic.img` against `payload\checksums.sha256` before writing.
- See [CHECKSUMS.md](CHECKSUMS.md).

---

## 8. Miscellaneous

- Samba TDB state, qBittorrent config and share configs were reset to first-run state and are recreated at boot; restart services/reboot if sharing misbehaves.
- First boot is slower (SSH key generation, modem data seeding, service state initialization).
- No commercial license is granted. Third-party firmware, drivers and `plink.exe` (PuTTY) follow their original licenses.
- Flashing and system modification can brick the device, erase data or break modem calibration. Continue only if you have backups and accept the risk.