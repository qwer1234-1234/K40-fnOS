# K40 fnOS V2.3.2 Optional Patch: Desktop Terminal (v1.0)

This optional patch adds a **Terminal** app to a K40 already running **K40 fnOS V2.3.2**. Its layout and interaction follow the Xiaomi 8 desktop terminal and are adapted to the K40 touch desktop, control API, virtual keyboard and clipboard policy.

- **Target system**: K40 fnOS V2.3.2 (fnOS 1.2.1011 / Linux 7.2.2-alioth #44)
- **Patch version**: v1.0 (2026-12-27)
- **Reflash required**: No. Kernel, boot, partitions and personal data are untouched
- **Phone reboot required**: No. Only the K40 control service and desktop browser are restarted
- **Rollback**: One-command rollback to the pre-install state
- **Release page**: <https://github.com/qwer1234-1234/K40-fnOS/releases/tag/v2.3.2>

> This patch is an optional add-on published after the V2.3.2 flash package and is **not** included in the original V2.3.2 image. Install it on an existing V2.3.2 system. Reapply it after reflashing V2.3.2 or if a major fnOS upgrade replaces the desktop files.

## 1. Download and checksums

| File | Size (bytes) | SHA256 |
|---|---:|---|
| `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip` | 178,479 | `cbd7018984643569907ad18987964a279ff0d2c8564e9c28c91193efd0a48abf` |
| `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip.sha256` | 106 | see Release asset |

Direct links:

- `https://github.com/qwer1234-1234/K40-fnOS/releases/download/v2.3.2/K40-fnOS-V2.3.2-terminal-patch-v1.0.zip`
- `https://github.com/qwer1234-1234/K40-fnOS/releases/download/v2.3.2/K40-fnOS-V2.3.2-terminal-patch-v1.0.zip.sha256`

Windows verification (CMD):

```bat
certutil -hashfile K40-fnOS-V2.3.2-terminal-patch-v1.0.zip SHA256
```

## 2. What it adds

- **Desktop entry**: a “终端” (Terminal) icon in the second position of the home app grid and in the bottom dock. The session survives returning home or switching apps; clearing recent tasks closes and cleans it up.
- **Local root PTY Bash**: prompt `root@K40:/#`, command history (↑/↓), Tab, Ctrl+C, Ctrl+D, clear screen and restart session. Typing `exit` and then entering another command starts a fresh session.
- **Multi-line code runner**: the “代码” panel runs Python 3 and Bash snippets, writing temporary files with cleanup afterwards.
- **Copy and paste**: copy selected/all terminal output and paste the system clipboard; adds a Chromium clipboard policy and backend fallback (50,000+ byte text, nginx body limit raised to 4 MB).
- **Virtual keyboard integration**: focusing the input lifts the terminal above the K40 virtual keyboard, the keyboard Enter key submits, and locking the screen hides the keyboard.
- **Auth and networking**: reuses the existing `/k40-mobile-api/`, `X-K40-Mobile` and `X-K40-Action-Token` auth. No new ports, no changes to fnOS login or firewall policy.

## 3. Files modified

| Path | Purpose |
|---|---|
| `/usr/local/share/k40-desktop/index.html` | Loads `terminal.css` / `terminal.js` |
| `/usr/local/share/k40-desktop/desktop.js` | Home grid, dock, native app lifecycle, keyboard hide on lock |
| `/usr/local/share/k40-desktop/terminal.js` | New terminal frontend |
| `/usr/local/share/k40-desktop/terminal.css` | New terminal styles and keyboard avoidance |
| `/usr/local/share/k40-mobile/server.py` | Adds `/terminal-*` API and PTY session management |
| `/usr/local/share/k40-mobile/k40_mobile.conf` | Raises `/k40-mobile-api/` body limit to 4 MB |
| `/usr/trim/nginx/conf/conf.d/k40_mobile.conf` | Synced by `ensure-nginx.sh` |
| `/etc/chromium/policies/managed/k40-clipboard.json` | Clipboard policy for desktop Chromium |
| `/usr/local/share/k40-mobile/fnos-guard/snapshot.tar.gz` | Guard snapshot refreshed after install/rollback |
| `/usr/local/sbin/k40-terminal-patch-rollback` | Local rollback helper |

Original files are backed up to `/var/lib/k40/terminal-patch-backup/`. The patch does not modify `boot-mode`, UPS/thermal/network/SMB settings, lock password, browser data or personal files, and never touches internal `sda*` partitions.

## 4. Install

### Option A — Windows one-click (recommended)

1. Extract `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip`.
2. Double-click `K40-Terminal-Patch-Windows.bat`.
3. Enter the K40 LAN IP; press Enter for the default username `admin`.
4. Enter the passwords as prompted: SSH password for `scp`, SSH password for `ssh`, then the phone `sudo` password.
5. Type `yes` if SSH asks to confirm the host key on the first connection.
6. Wait for “安装完成”. The desktop browser restarts automatically; unlock the screen if a lock screen appears, then open “终端”.

> Windows 10/11 needs the built-in OpenSSH Client (`scp` / `ssh`). The BAT files are GBK-encoded with CRLF line endings for Chinese Windows CMD.

### Option B — Manual Linux / macOS / WSL

```bash
scp K40-fnOS-V2.3.2-terminal-patch-v1.0.zip admin@<K40_IP>:/tmp/
ssh -t admin@<K40_IP>
cd /tmp && unzip -o K40-fnOS-V2.3.2-terminal-patch-v1.0.zip
cd K40-fnOS-V2.3.2-terminal-patch-v1.0
sudo bash install.sh
```

Or upload only the self-extracting file:

```bash
scp K40-fnOS-V2.3.2-terminal-patch-v1.0/K40-fnOS-V2.3.2-terminal-patch-v1.0.run admin@<K40_IP>:/tmp/
ssh -t admin@<K40_IP> "sudo bash /tmp/K40-fnOS-V2.3.2-terminal-patch-v1.0.run"
```

### Read-only check and status

```bash
ssh -t admin@<K40_IP> "sudo bash /tmp/K40-fnOS-V2.3.2-terminal-patch-v1.0.run --check"
ssh -t admin@<K40_IP> "sudo bash /tmp/K40-fnOS-V2.3.2-terminal-patch-v1.0.run --status"
```

## 5. Verify after installation

Open **终端** from the home grid or dock. The status should read `已连接 · root@K40` and the prompt `root@K40:/#`. Run `uname -a` (should report `7.2.2-alioth #44`), try the “代码” panel with `print("hello K40")`, and focus the input box to confirm the virtual keyboard lifts the input bar above it.

## 6. Rollback

Use any of:

- Windows: double-click `K40-Terminal-Patch-Rollback-Windows.bat`.
- On the phone:
  ```bash
  ssh -t admin@<K40_IP> "sudo /usr/local/sbin/k40-terminal-patch-rollback"
  ```
- With the `.run` file:
  ```bash
  ssh -t admin@<K40_IP> "sudo bash /tmp/K40-fnOS-V2.3.2-terminal-patch-v1.0.run --rollback"
  ```

Rollback restores the original desktop, server, nginx config and guard snapshot, removes the added terminal files and clipboard policy, and restarts the same services. No phone reboot is needed. The “终端” entry disappears after rollback.

To remove the backup and helper afterwards:

```bash
ssh -t admin@<K40_IP> "sudo rm -rf /var/lib/k40/terminal-patch-backup /usr/local/sbin/k40-terminal-patch-rollback"
```

## 7. Notes and limitations

- This is a line-oriented PTY terminal (same approach as the Xiaomi 8 reference), intended for `bash`, `python3` and system-maintenance commands. Full-screen curses apps such as `vim` or `htop` are not specially rendered.
- The shell runs as `root`. Keep SSH and fnOS credentials safe and do not expose the K40 web UI to untrusted networks.
- The patch restarts only `k40-mobile-web.service` and `k40-desktop-browser.service`; it does not reboot the phone or change UPS, thermal, SMB, storage or boot-mode settings.
- If you reflash V2.3.2 or a future fnOS upgrade replaces files under `/usr/local/share/k40-desktop/`, reinstall this patch.
- LAN access to `/k40-mobile-api/` still requires a valid fnOS login session; this is the existing security policy, not a patch issue.

## 8. Real-device validation (2026-12-27)

Verified on a K40 (192.168.5.33, fnOS 1.2.1011 / Linux 7.2.2-alioth #44) end to end:

1. Restored the unpatched V2.3.2 stock state; `--check` passed and `--status` reported not installed.
2. Installed with the self-extracting `.run`; all file SHA256 values matched `payload/SHA256SUMS.txt`; `k40-mobile-web`, `k40-desktop-browser`, `trim_nginx`, `k40-desktop` and `k40-fnos-guard.timer` were `active`.
3. Terminal API regression passed: auth check (no token → 403), initial prompt `root@K40`, command execution, resize, Python/Bash code runs, normal and 50,009-byte clipboard, exit and close cleanup, no `/tmp/k40-term-*` leftovers.
4. `.run --rollback` succeeded: original file hashes restored, `terminal.js`/`terminal.css`/clipboard policy removed, `/terminal-start` returned 404, backup marked `.rolled_back`.
5. Reinstalled the final state and passed the full API regression again; `k40-fnos-guard check` returned `ok: true`, `issues: []`.