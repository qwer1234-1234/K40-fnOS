# Third-Party Notice

This is an unofficial community project. It is not affiliated with Xiaomi, Redmi, POCO, Qualcomm or fnOS.

Third-party components referenced, bundled or redistributed in release assets include:

- **fnOS** system files, services, firmware and rootfs base — governed by their respective licenses/terms.
- **Linux kernel 7.2.2-alioth** and Qualcomm SM8250/alioth drivers, firmware and mainline/community patches — governed by GPL and firmware licenses.
- **PuTTY `plink.exe` 0.85** — used on Windows to upload patches over SSH; governed by the PuTTY license.
- **adb.exe / AdbWinApi.dll / AdbWinUsbApi.dll** — Android SDK Platform Tools, governed by their original license.
- **BusyBox** (ARM64 static binary in the flash package) — governed by GPLv2.
- **Python / OpenSSL / systemd / Debian packages** in rootfs — governed by their original licenses.

No commercial license is granted for this repository. You are responsible for complying with the original licenses of any component you redistribute and for the risks of flashing or modifying your device.

Never publish device-unique data such as IMEI, EFS/modem backups, Wi-Fi passwords or SSH private keys.