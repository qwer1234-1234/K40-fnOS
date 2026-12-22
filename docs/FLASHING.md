# Redmi K40（alioth）飞牛 fnOS 通用刷机包说明

> 适用机型：Redmi K40 / K40 5G / POCO F3 / Mi 11X（代号 **alioth**，骁龙 870）
> 刷机方式：**方案 1** —— 只恢复 fnOS 系统盘并写 boot，**不自动分区、不格式化、不改动 `fnos_vol`**
> 默认登录：`admin` / `admin1234567891011`（首次登录后请立即修改）
> Web 管理：`http://<手机IP>:5666` 或 `http://<手机IP>:5667`

---

## 一、刷机前必须手动准备

本安装包只检查分区，不会替你创建或格式化分区。请先解锁 Bootloader，在 TWRP 或分区工具中准备好：

| GPT 分区名（PARTLABEL） | 大小 | 文件系统 | 用途 |
|---|---:|---|---|
| `fnos_root` | 建议 ≥ 24 GiB，最低 12 GiB | **ext4** | 飞牛系统盘（安装时会清空该分区内容） |
| `fnos_vol` | 按需，例如 ≥ 16 GiB | 建议空白/未格式化 | 进入飞牛后用于创建存储池 |

要求与提醒：

1. 分区名必须严格为 `fnos_root` 和 `fnos_vol`。
2. `fnos_root` 必须已经是 ext4；安装脚本不会格式化它。
3. `fnos_vol` 不会被安装包格式化或写入；已有数据会保留。
4. 建议先备份重要数据；刷机会覆盖目标槽位的 `boot` 和 `fnos_root`。
5. 电脑需能识别 TWRP 下的 ADB 设备，且同一时间只连接一台手机。

---

## 二、刷机步骤

1. 手机关机后进入 **TWRP Recovery**，用 USB 连接电脑。
2. 解压本刷机包，双击 **`安装飞牛.bat`**（会调用 `安装飞牛.ps1`）。
3. 按提示确认前提条件；脚本会校验 payload 的 SHA256、检查 ADB 设备、确认机型为 `alioth`、检查 `fnos_root` 为 ext4 且容量 ≥ 12 GiB。
4. 选择刷入槽位 **A** 或 **B**，并再次输入同一槽位确认。
5. 输入大写 **`YES`** 确认写入。
6. 脚本会自动把目标槽位的原 boot 备份到 `backup\<时间戳>\boot_A.before.img` 或 `boot_B.before.img`，并保存分区信息。
7. 脚本通过 USB 流式传输约 2.1 GiB 的 `payload\fnos-rootfs.tar.gz` 到 `fnos_root`，成功后把 `payload\boot-fnos-generic.img` 写入目标槽位 `boot_a` 或 `boot_b`。
8. 写入完成后重启手机。

> 整个 rootfs 传输过程中不要拔 USB 线。若 rootfs 恢复失败，脚本不会写 boot；若写 boot 失败，可用备份的 `boot_X.before.img` 还原。

---

## 三、启动方式

- **刷入 A 槽**：正常开机通常从 A 槽进入 fnOS；若仍进入 Android，请检查当前活动槽。
- **刷入 B 槽**：K40 上正常开机可能不加载 B 槽；请关机后长按 **音量上 + 电源键**，走 Recovery 路径启动 B 槽 fnOS。若普通开机停在 fastboot，也用该组合键。
- 首次启动约 30 秒到数分钟；首次开机自动完成 SSH 主机密钥生成、modem 数据从**本机分区**初始化等。
- 进入飞牛 Web 后，在【存储空间】中选择 `fnos_vol` 对应磁盘/分区创建存储池。存储池创建后，`k40-assemble-md.service` 会按 `PARTLABEL=fnos_vol` 自动组 md 阵列。

---

## 四、刷机包内容

### 1. 启动镜像 `payload/boot-fnos-generic.img`

- 基于 Linux **7.2.2-alioth #43** 内核与通用 initramfs；
- initramfs 按 GPT `PARTLABEL=fnos_root` 查找并挂载根分区，不硬编码 `/dev/sda36`；
- 保留隐藏 Android 第二 UFS LUN 的逻辑，避免存储管理误挂 Android 分区；
- 保留 USB NCM/ACM 救援 shell；
- 包含 Venus V4L2 视频编解码、Adreno 650/GMU、ath11k Wi-Fi、蓝牙、音频/触控、快充、SDX55M 基带、fnOS lockless md bitmap 兼容、相册写入权限等已验证驱动/补丁。

### 2. 系统盘 `payload/fnos-rootfs.tar.gz`

已做隐私清理的通用 fnOS rootfs 快照（不含 `/vol1` 用户文件、日志与开发备份）：

- `/lib/modules/7.2.2-alioth/`：完整内核模块（venus、md-mod、MHI/ESOC/rmtfs/qcom、Wi-Fi/蓝牙/GPU/音频等）；
- `/lib/firmware/`：Adreno 650、SDX55M 全部基带镜像、ath11k/QCA6390、BT/音频/DSP 等固件；
- 移动网络、MHI、USB 网络、SSH、GPU 转码、相册权限、时区、启动优化等服务与脚本；
- 原机 **WiFi 配置/密码、SSH authorized_keys、SSH 主机密钥、machine-id、NetworkManager 状态、IMEI/EFS 基带备份、Photo DB、日志与缓存** 均已移除；
- CPU/GPU/内存显示、UPS 充电上下限/USB 直供、右侧电量状态栏、资源管理进程修复等由配套 BAT 安装（刷机包本身只提供底层系统）。

### 3. 安装工具

- `tools/adb.exe` 及 DLL；
- `tools/arm64/busybox`、`precheck.sh`、`restore_rootfs.sh`、`write_boot.sh`。

---

## 五、安装后的联网与登录

- 有线/USB 网络：`usb0` 固定地址 `172.16.42.1/24`，可用于救援或直连电脑。
- 局域网访问：用手机当前局域网 IP 访问 `:5666` / `:5667`；可在路由器后台查看 IP。
- 默认账号：`admin`；默认密码：`admin1234567891011`。首次登录后请修改密码。
- 原机 WiFi 不会随包带入；进入系统后请自行连接你的 WiFi。
- 移动网络：rootfs 不携带任何人的 IMEI/EFS；首次启动由 `k40-rmtfs-seed.service` 从本机 `modemst1/modemst2/fsg/fsc/mdm1m9kefs1/2/3` 分区读取到 `/var/lib/rmtfs`，保留本机串号与校准。MHI 枚举可能需要 20~90 秒，请耐心等待；若仍无服务，检查 SIM 卡并重启系统。
- fnOS 授权文件与 machine-id 已重置，首次启动会自动生成；如页面提示激活/登录，请按页面提示操作。

---

## 六、配套修复 BAT

刷机进入 fnOS 后，在 Windows 电脑运行 **`K40-fnOS-allinone-fixes.bat`**（需与 K40 在同一局域网）：

- 依次输入 K40 飞牛 IP 和登录用户名（默认 `admin`），按提示输入密码；
- 脚本自动获取 SSH 主机密钥指纹并连接，通过 `sudo` 提权安装；
- 安装内容：电源键单击亮/熄屏、长按 3 秒关机、亮屏 5 分钟自动熄屏；CPU/GPU 型号、架构、核心数与内存规格/频率显示；资源管理进程/服务列表修复；UPS 充电上下限与低电量百分比通知 + 2 分钟后自动关机；USB 直供模式（阈值与充电上限同值）；右侧状态栏电量/UPS 规则/供电显示。
- 备份保存在目标机 `/var/backups/k40-allinone/<时间戳>/`。
- **fnOS 大版本升级可能覆盖补丁，升级后重新运行该 BAT 即可。**

---

## 七、备份与回退

每次安装会在 `backup\<时间戳>\` 保存：

- `boot_A.before.img` 或 `boot_B.before.img`；
- `partitions.txt`；
- `sda-gpt-head.bin`（如读取成功）。

启动失败时，可在 TWRP 里把备份的 `boot_X.before.img` 写回对应 `boot_X` 分区，或重新运行安装包选择另一槽位。要切回 Android（例如仅 B 槽刷了 fnOS、A 槽仍是 Android）：重启到 fastboot，执行：

```bash
fastboot --set-active=a
fastboot reboot
```

---

## 八、限制与注意事项

1. 本方案不会自动创建/扩容/格式化分区，也不会迁移 `/vol1` 数据。
2. 仅适用于 K40/alioth；不要刷到其他机型。
3. B 槽启动依赖 Recovery 组合键，正常开机可能进 fastboot。
4. 移动网络/5G 在部分地区需要等待自愈或手动重启；属于社区移植限制。
5. 手机长期插电做 NAS 时注意散热与电池安全；建议开启 UPS 充电上限/USB 直供并做好备份。
6. 资源管理中进程“硬盘读写”列显示 0/- 属内核限制；CPU/GPU 功耗与频率随温度动态变化。
7. 刷机包不包含任何人的私人文件；请勿公开分享你自己的 EFS/基带备份、WiFi 密码或 SSH 私钥。
8. 首次启动后建议修改默认密码并检查 fnOS 激活状态。