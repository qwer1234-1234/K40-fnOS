# FAQ

## Flashing & Boot

### Q1. After installation, is it a fresh system or the old account?

It is re-initialized. The rootfs has no original Wi-Fi profiles, SSH keys, machine-id or license data. Only the public default local administrator remains:

- Username: `admin`
- Password: `admin1234567891011`

Change it after first login. Connect your own Wi-Fi, create a storage pool, and complete fnOS activation/login on screen if requested.

### Q2. What is the SSH password?

The same default: `admin` / `admin1234567891011`. Change it after first login and never commit the changed password to scripts or public repos.

### Q3. Why is the package over 2 GiB and how do I extract it?

GitHub limits each asset to 2 GiB, so Releases split it into `.zip.001` and `.zip.002`. Merge first in Windows CMD:

```bat
copy /b K40-fnOS-flashpkg.zip.001 + K40-fnOS-flashpkg.zip.002 K40-fnOS-flashpkg.zip
```

Do not extract `.001` directly.

### Q4. Slot B stops at fastboot or does not boot fnOS.

Normal power-on may not load slot B. Power off and hold **Volume Up + Power** to boot through Recovery. If it still fails, write `backup\<timestamp>\boot_B.before.img` back to `boot_b` in TWRP or flash slot A.

### Q5. Only slot B was flashed with fnOS; how do I quickly switch back to Android slot A?

Enter fastboot (power off, hold **Volume Down + Power**, or run `reboot bootloader` as root inside fnOS), then on a PC:

```bash
fastboot --set-active=a
fastboot reboot
```

If slot A Android is intact, it boots normally. Do not erase or overwrite `boot_a`.

### Q6. fnOS “Settings” crashes or errors when opened.

Run the latest `K40-fnOS-allinone-fixes.bat`, which replaces `Setting-k40hw.js` and `index-D1auxRov.js` and patches nginx `/k40-assets/`. Hard-refresh the browser (Ctrl+F5) or clear cache. If it still fails:

1. Confirm the BAT reported the frontend/nginx patch succeeded.
2. Check `/var/backups/k40-allinone/<timestamp>/`.
3. Inspect `journalctl -u nginx --no-pager -n 100` and browser console.
4. Restore the backed-up `Setting-k40hw.js` and report the logs.

### Q7. What happens if I click “System Update” inside fnOS?

A system update may overwrite `/usr/trim/www/assets`, nginx configs and services, causing CPU/GPU/RAM display, sidebar battery card, UPS page and process-list patches to revert, and potentially overwrite K40 services such as `k40-assemble-md.service`. Back up before updating, then rerun the BAT after updating. Major frontend changes may require a new patch version; worst case, reflash this package.

---

## Networking & Features

### Q8. After reboot it stays on “searching/registering network”.

1. Wait 20–90 seconds for MHI modem enumeration.
2. Confirm the SIM is inserted, active and has balance.
3. Wait about 30–60 seconds for `k40-modem-mode.service` to force LTE fallback after detecting a stuck 5G registration (the new BAT reduces the threshold to 30 s).
4. Restart the service or phone:
   ```bash
   sudo systemctl restart k40-modem-mode.service
   ```
5. Check APN (`cmnet`/`ctnet`/`3gnet`); special SIMs may need manual APN.
6. Inspect `journalctl -u k40-modem-mode -u k40-wait-mhi --no-pager -n 100` for MHI or calibration errors.

### Q9. Does USB OTG still work on K40?

Yes. Keyboards, mice and flash drives work in fnOS. Use a powered hub for high-power devices; simultaneous OTG and charging may be constrained by USB role/power.

### Q10. Processes now show up, but disk read/write is always 0 or -.

K40's kernel lacks `/proc/<pid>/io`. The patch only makes `resmon_service` stop failing so process/service lists work; 0/- for IO is expected.

### Q11. What if charge lower and upper limits are equal? Is 79% / 80% okay?

Keep `min < max`. Equal values (e.g. 80/80) have no hysteresis and may toggle charging frequently. 79/80 works with a small hysteresis for keeping high charge, but toggles more often; 60–80% is recommended for always-plugged use. The USB direct-supply threshold is tied to the charge upper limit.

### Q12. Does USB direct supply truly stop battery charging/discharging?

Almost idle, not physically zero. The policy adjusts based on USB input capability (~500mA FCC and dynamic ICL) and load with EMA smoothing. Sudden load changes may still cause small charge/discharge. It reduces full-charge stress and cycling; it is not hardware bypass.

### Q13. Low-battery notification or auto shutdown did not trigger.

Check:

1. UPS policy master switch is enabled.
2. Shutdown wait mode is “until battery low”.
3. Entered percentage is valid and below current battery.
4. fnOS notification service works.
5. `systemctl status k40-ups-policy.service` and `journalctl -u k40-ups-policy -n 100`.

During the 2-minute countdown, reconnecting a charger or rising battery may cancel shutdown according to policy.

### Q14. CPU/GPU/RAM info is wrong or missing.

1. Confirm the latest BAT completed successfully.
2. Hard-refresh (Ctrl+F5) or clear cache to load `/k40-assets/`.
3. Check `/usr/trim/www/assets/Setting-k40hw.js` exists.
4. Verify fnOS version compatibility (tested 1.2.1011); major updates may need an updated patch.

### Q15. What is the power draw?

In the test setup (idle, screen off, USB input), average system power at USB input is about **2.0–2.4 W** (~2.14–2.24 W). Screen-on, Wi-Fi, storage I/O and transcoding increase it notably. Raw `pm8150b-charger/current_now` reads about 1/5 of actual input current.

### Q16. Can I still use my Wi-Fi?

Yes, but it is not carried over. Connect your Wi-Fi in fnOS network settings after first boot.

---

## BAT & Maintenance

### Q17. BAT fails to fetch SSH host key fingerprint or cannot connect.

- Ensure PC and K40 are in the same LAN and IP is reachable.
- Ensure Windows 10/11 OpenSSH tools (`ssh-keyscan.exe`, `ssh-keygen.exe`) exist under `C:\Windows\System32\OpenSSH\`.
- Ensure port 22 and username/password are correct.
- Check `preflight.log` and `install.log` printed by the script.
- New SSH host keys are generated after reflashing; the BAT fetches the fingerprint dynamically each time. Other SSH clients may need old known_hosts entries removed.

### Q18. Does using a newer BAT over an older version cause problems?

No. The BAT backs up files it overwrites to `/var/backups/k40-allinone/<timestamp>/`, reapplies patches and restarts services. Already-patched `resmon_service` is detected and skipped; new services such as `k40-console-header` and `k40-appcenter-permfix` are installed and enabled at boot. Old backup directories are kept.

The new FN Connect and cellular fixes are idempotent too: existing unique `device_id`/`machine_id` values are never rotated, and matching `PrivateTmp=false` / `K40_MODE_BAD=30` drop-ins do not restart nginx or the modem service. Only the first upgrade from an old image generates new IDs and restarts account/FN services once.

### Q19. How do I uninstall patches / restore the original UI?

Copy files back from `/var/backups/k40-allinone/<timestamp>/` to their original paths and restart services/reboot, or reflash the package rootfs (erases other system-partition changes but leaves `fnos_vol` untouched).

### Q20. fnOS asks for activation/login on first boot.

The old license file was removed and machine-id reset, so first boot may regenerate licensing or request login/activation. Follow the on-screen steps. Local administrator remains `admin / admin1234567891011`.

---

## New Patches: Fixed Console Header & App-Center Permission Fixer

### Q21. App Center fails to install DDNS-GO (or another app) with `permission denied` / “script failed for unknown reason”.

**Cause**: after extraction, the package directory (e.g. `/vol1/appcenter-downloads/DDNS-GO-6.18.3-tpk`) may lose its execute bits (`644`). The package declares `run-as: package`, so the app user cannot enter the directory to run `cmd/install_init`:

```text
fork/exec /vol1/appcenter-downloads/DDNS-GO-6.18.3-tpk/cmd/install_init: permission denied
```

**Fix**:

1. Run the latest `K40-fnOS-allinone-fixes.bat` to install `k40-appcenter-permfix.service`.
2. Check the service:
   ```bash
   systemctl status k40-appcenter-permfix.service
   journalctl -u k40-appcenter-permfix -n 50 --no-pager
   ```
3. Make sure `/vol1/appcenter-downloads` exists and the storage pool is mounted at `/vol1`.
4. Retry the App Center installation. The service fixes all `*-tpk` directories, DDNS-GO's `@appcenter/@appdata/@appmeta` directories, and `/vol1/@appshare` + `/vol1/@appshare/fnosBrowser`.

If installing Chrome (`fygo-browser`) fails with “cannot create browser data or download directory, check storage and directory permissions”, `trimacl` has reset `/vol1/@appshare/fnosBrowser` permissions; the new `k40-appcenter-permfix` repairs it with its 1-second fallback scan, so manual `chmod` is unnecessary. DDNS-GO listens on port `9876` by default after installation; launch the browser app from App Center as usual.

If there are no fixer log entries and installation still fails, inspect `ls -ld /vol1/appcenter-downloads /vol1/appcenter-downloads/*-tpk` and App Center logs. If your storage pool is not at `/vol1`, adjust the paths in the script.

### Q22. The phone screen is flooded by logs, hiding the fnOS logo and login IP.

Run the latest `K40-fnOS-allinone-fixes.bat` to install `k40-console-header.service`. It pins the fnOS logo, hostname, login IP and Web UI address at the top of tty1, with system logs scrolling below. Verify:

```bash
systemctl status k40-console-header.service
journalctl -u k40-console-header -n 50 --no-pager
```

If the screen is still cleared:

1. Check `/etc/systemd/system/getty@tty1.service.d/10-k40-header.conf` exists.
2. Check that `agetty` in `/etc/systemd/system/getty@tty1.service.d/override.conf` includes `-i`.
3. Re-run the BAT after any major fnOS upgrade.

### Q23. Does the fixed console header use many resources or affect SSH?

It does not affect SSH or the Web UI. The script only checks `/etc/issue` and `/dev/vcsa1` every 1.5 seconds and redraws only when the IP, console size or header changes. It only touches the local tty1 physical console.

### Q24. Does the app-center permission fixer change file contents or ownership?

No. It only adds missing execute bits with `chmod` on directories and `server/ddns-go-*` files. It does not change ownership, write file contents or modify user data under `/vol1`.

---

## New Patches: FN Connect, Cellular Self-Heal & Re-Running Upgrades

### Q25. Enabling FN Connect shows `FN Gateway Issue 100000101`, or the FN account and remote access are kicked after a while. What should I do?

There can be two separate issues:

1. **`100000101` gateway check failure**: `trim_nginx` runs with `PrivateTmp=true`, giving nginx a separate mount namespace; `network_service` fails to validate `/proc/<nginx>/exe`. The new BAT installs `/etc/systemd/system/trim_nginx.service.d/20-k40-shared-tmp.conf` (`PrivateTmp=false`) and restarts `trim_nginx`.
2. **Account unbind / 401**: every image shares the legacy `/etc/device_id`, so the cloud may treat devices as duplicates and send `Got Account Unbind`. The new BAT generates a unique `device_id` and synchronizes `/usr/trim/etc/machine_id` (handling its immutable attribute).

After running the new BAT on an old image/old script:

1. Sign out of the FN page and sign in again;
2. Enable FN Connect again;
3. Verify:
   ```bash
   systemctl show -p PrivateTmp --value trim_nginx   # should be no
   cat /etc/device_id
   cat /usr/trim/etc/machine_id                       # first 32 chars must match
   tail -n 30 /var/log/trim-connect/pxy.info.log      # run id must start with the new device_id
   ```
If `Got Account Unbind` and `401` no longer appear, the fix is working. If it still disconnects, check whether `pxy.info.log` reports `network is unreachable` (that is a network outage, not an account kick — see Q26).

### Q26. On cellular data it loses Internet after 2–3 minutes and FN remote drops. Is it the account or the modem?

Check `/var/log/trim-connect/pxy.info.log`:

- `Got Account Unbind`, `account auth failed`, `401`: device-ID/account binding issue — see Q25.
- `network is unreachable`, `dial tcp ...: connect: network is unreachable`, together with `3GPP registration state changed (home -> idle)` in ModemManager: the **5G modem registration is stuck**, not an FN account kick.

Cause: after a 5G NR cell disappears or the network rejects NR registration, the ported SDX55 modem can stay in `state=4 (roaming)`, `tech=0` and fail to fall back to LTE. The new BAT shortens the forced LTE fallback threshold from 120 s to 30 s; if 5G drops again after write-back, it locks LTE for the rest of the boot.

Inspect and recover manually:

```bash
systemctl show -p Environment --value k40-modem-mode   # should contain K40_MODE_BAD=30
mmcli -m any | grep -E 'state:|access tech|signal quality'
journalctl -t k40-modem-mode.sh -n 40 --no-pager
```

If 5G repeatedly stalls, lock LTE only — FN remote access, DDNS and IPv6 work normally on LTE.

### Q27. I ran an older BAT or manually patched device_id/machine_id. Will the new BAT conflict?

No. `k40-fn-identity-fix.py` is idempotent:

- `/etc/device_id` is regenerated only when missing, malformed, or still the legacy `be518d480b214e8a8d101bbd85ae1fe1`; any valid unique ID is preserved;
- `/usr/trim/etc/machine_id` is rewritten only when missing or when its first 32 chars do not match `device_id`, handling `chattr +i` automatically;
- when neither ID changes, `accountsrv` / `trim_connect` are not restarted;
- matching nginx and cellular drop-ins do not restart their services, and overwritten files are backed up under `/var/backups/k40-allinone/<timestamp>/`.

Therefore old BAT → new BAT, manual fixes → new BAT, and repeated runs of the new BAT do not stack conflicts or rotate the device ID again.
