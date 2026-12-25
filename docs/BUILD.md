> **Release 附件名使用 ASCII**（`K40-fnOS-flashpkg.zip.001/.002`、`K40-fnOS-allinone-fixes.bat`），因为 GitHub 会移除 Release 附件名中的非 ASCII 字符；本地构建产物仍使用下文的原始中文名。

# 源码构建

本页说明如何从仓库源码重建 BAT、boot 镜像与刷机包。

---

## 一、环境要求

- Windows 10/11（构建/运行 BAT，自带 `ssh-keyscan`/`ssh-keygen`）
- Python 3
- Linux 或 WSL Ubuntu（处理 ext4/rootfs 打包）
- 刷机包还需要：TWRP、ADB 驱动、已准备分区的 K40

---

## 二、构建全套修复 BAT

`allinone-bat/` 包含全部运行时文件与内嵌压缩包：

| 文件 | 作用 |
|---|---|
| `main_template.bat` | BAT 主流程模板（输入 IP/用户名/密码、获取主机指纹、上传、提权、清理） |
| `bootstrap.ps1` / `prompt.ps1` | 自解压与无回显密码输入 |
| `plink.exe` | PuTTY 0.85，用于 SSH 上传 |
| `k40-powerkey`、`.service`、`99-k40-powerkey.conf` | 电源键与自动熄屏 |
| `Setting-k40hw.js`、`index-D1auxRov.js` | 硬件信息、UPS 页面与右侧状态栏前端补丁 |
| `server.py`、`k40-ups-policy`、`.service` | UPS/充电/直供后端策略 |
| `k40-console-header`、`.service`、`10-k40-header.conf` | 控制台顶部固定 logo/IP 与滚动日志 |
| `k40-appcenter-permfix`、`.service` | 应用中心 `*-tpk` 与 DDNS-GO 目录权限自动修复 |
| `k40-allinone-install.sh` | 目标机安装脚本 |

构建：

```bash
cd allinone-bat
python build_bat.py
python verify_bat.py
```

输出：`allinone-bat/dist/K40-飞牛全套修复设置.bat`

`build_bat.py` 使用 GBK 编码生成 BAT（适配中文 Windows CMD），并校验每个内嵌段与源文件一致；`verify_bat.py` 还会检查：
- 17 个内嵌段齐全；
- 未硬编码旧设备 SSH 主机密钥；
- 包含 `ssh-keyscan` / `HOSTKEY_FILE` 动态指纹逻辑；
- `index-D1auxRov.js` 包含 UPS/电量接口；
- 控制台固定标题脚本、`10-k40-header.conf` 与 `*-tpk` 权限修复脚本均已嵌入并在上传列表中。

也可以用 Python 参数指定输出路径：

```bash
python build_bat.py /path/to/output.bat
```

---

## 三、构建 boot-fnos-generic.img

`tools/` 中提供：

- `extract_boot.sh <boot.img> [outdir]`：拆分 Android boot 镜像并解包 ramdisk；
- `init_fnos_generic.sh`：通用 fnOS initramfs 启动脚本；
- `build_boot_generic.sh`：替换 ramdisk 并重新打包 boot 镜像；
- `stage1_rootfs.sh`：rootfs 目录初始骨架与 `k40-assemble-md` 脚本（参考）。

例：

```bash
RD_SRC=/path/to/ramdisk-dir SRC_BOOT=/path/to/source-boot.img \
  ./tools/build_boot_generic.sh payload/boot-fnos-generic.img
```

---

## 四、rootfs 隐私清理与打包

基础 rootfs 来自 fnOS 安装镜像（解包到例如 `/opt/k40-rootfs-clean`）。发布前需完成：

1. 应用 `tools/stage1_rootfs.sh`、`rootfs-overlay/` 中的首次开机脚本/服务：
   - `usr/local/bin/k40-rmtfs-seed.sh`
   - `etc/systemd/system/k40-rmtfs-seed.service`
   - `etc/systemd/system/k40-ssh-keygen.service`
   - `usr/local/bin/k40-fn-identity-fix.py` + `etc/systemd/system/k40-fn-identity-fix.service`（V2.1.0 起内置，启用 `multi-user.target.wants` 链接；首次开机生成唯一 `/etc/device_id`、`/usr/trim/etc/machine_id` 并同步 trim-sac capabilities 的 machineId，无需再运行 BAT）
2. 清理原设备信息（类别）：
   - `/etc/NetworkManager/system-connections/*` 中的个人 WiFi 配置与连接 timestamp；
   - `/var/lib/NetworkManager/` 下的 leases、seen-bssids、timestamps、secret_key、state；
   - `/root/.ssh/authorized_keys`、`/root/.viminfo`、`/root/.lesshst`、`/root/.docker/` 和开发备份；
   - `/var/lib/rmtfs/*.bin`、`/var/lib/mhi-efs/*`（IMEI/EFS/射频校准）；
   - 旧 SSH 主机密钥 `/etc/ssh/ssh_host_*`；
   - 旧 `/etc/machine-id` 与 `/var/lib/dbus/machine-id`，以及 `etc/trim/trim-sac/push/capabilities/*.json` 中的旧 machineId；
   - `etc/trim/trim.lic`（旧设备授权）与 fnOS 远端连接证书；
   - 相册/日志/应用数据库（Photo DB、eventlogger、qBittorrent 配置、Samba TDB、upower 历史、PostgreSQL 备份 CSV/日志等）；
   - `/share/home/1000/webdav` 旧共享链接与 `/var/lib/k40/last-seen` 等运行状态；
   - `/usr/trim/nginx/logs/`、`/var/tmp/` 监控/临时文件、`/etc/issue` 里的局域网 IP、`/etc/device_id.bak-*` 等备份；
   - `/opt/qnn/backup`、`/opt/qnn/test`、`/opt/qnn/mobilenet`、`/opt/qnn/clip/test`、`/opt/qnn/face/samples` 等测试/备份/示例图片（V2.1.0 只保留 QNN 运行时、模型与服务）。
3. 创建 `/home/admin`（uid/gid 与 `/etc/passwd` 中 admin 一致）并保留默认公开密码；
4. 重新打包（不要带 xattrs，兼容 busybox tar）：

```bash
cd /opt/k40-rootfs-clean
tar --no-xattrs --no-acls --numeric-owner -czpf \
  /path/to/payload/fnos-rootfs.tar.gz .
```

5. 更新刷机包内 `payload/checksums.sha256`：

```text
<sha256>  fnos-rootfs.tar.gz
<sha256>  boot-fnos-generic.img
```

> 不要在仓库或发行包中保留 `nv_fsg.img`、`nv_mdm1m9kefs*.img`、EFS 备份、真实 IP、WiFi 密码、SSH 私钥等文件。

---

## 五、组装刷机包 ZIP

`flash-package/` 目录需包含：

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

压缩为 `K40-fnOS-flashpkg.zip`。由于超过 GitHub 2 GiB 单文件限制，在 Linux 下切分：

```bash
split -b 1900M K40-fnOS-flashpkg.zip K40-fnOS-flashpkg.zip.part-
mv K40-fnOS-flashpkg.zip.part-aa K40-fnOS-flashpkg.zip.001
mv K40-fnOS-flashpkg.zip.part-ab K40-fnOS-flashpkg.zip.002
```

Windows 用户合并（见 README/FLASHING）：

```bat
copy /b K40-fnOS-flashpkg.zip.001 + K40-fnOS-flashpkg.zip.002 K40-fnOS-flashpkg.zip
```

最后把各资产 SHA256 写入 `docs/CHECKSUMS.md` 与 Release 的 `SHA256SUMS.txt`。