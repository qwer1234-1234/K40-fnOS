# Redmi K40（alioth）飞牛 fnOS V2.2.0 完整刷机包说明

> 适用机型：Redmi K40 / K40 5G / POCO F3 / Mi 11X（代号 **alioth**，骁龙 870）
> 版本：**V2.2.0**（基于 V2.1.0 结构，由当前 K40 实机 fnOS 提取并彻底清除个人数据后制作；已内置全部修复与 AI 加速组件，**刷机后无需再运行 BAT**）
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
7. 脚本通过 USB 流式传输约 2.8 GB 的 `payload\fnos-rootfs.tar.gz` 到 `fnos_root`，成功后把 `payload\boot-fnos-generic.img` 写入目标槽位 `boot_a` 或 `boot_b`。
8. 写入完成后重启手机。

> 整个 rootfs 传输过程中不要拔 USB 线。若 rootfs 恢复失败，脚本不会写 boot；若写 boot 失败，可用备份的 `boot_X.before.img` 还原。

---

## 三、启动方式

- **刷入 A 槽**：正常开机通常从 A 槽进入 fnOS；若仍进入 Android，请检查当前活动槽。
- **刷入 B 槽**：K40 上正常开机可能不加载 B 槽；请关机后长按 **音量上 + 电源键**，走 Recovery 路径启动 B 槽 fnOS。若普通开机停在 fastboot，也用该组合键。
- 首次启动约 30 秒到数分钟；首次开机自动完成：
  - 生成唯一 `/etc/device_id` 与 `/usr/trim/etc/machine_id`（`k40-fn-identity-fix.service`），同步 trim-sac machineId，并重启已启动的 FN Connect 服务；
  - 生成 SSH 主机密钥（`k40-ssh-keygen.service`）；
  - 从**本机**基带分区读取 modem 数据到 `/var/lib/rmtfs`（`k40-rmtfs-seed.service`）；
  - 启用 zram、电源键/UPS、状态栏、控制台固定标题、四网 APN、应用中心权限守护、QNN/AI 加速等服务。
- 进入飞牛 Web 后，在【存储空间】中选择 `fnos_vol` 对应磁盘/分区创建存储池。存储池创建后，`k40-assemble-md.service` 会按 `PARTLABEL=fnos_vol` 自动组 md 阵列。

---

## 四、V2.2.0 刷机包内容

### 0. V2.2.0 主要变化

- **实机快照制作**：基于当前 K40 运行中的 fnOS 系统完整提取，保留 V2.1.0 之后新增的 K40 控制面板快捷开关、短信模块限制提示、温度保护/充电上限策略、NUT UPS、自动 SMB 共享、配置备份/恢复等全部 K40 适配内容。
- **V2.2.0 重新打包修订（2026-12-26，版本号保持 V2.2.0）**：补回 QNN MobileNetV2 图像分类运行文件（`/opt/qnn/mobilenet/{qnn_classify.py,libmobilenet_v2.so,imagenet_classes.txt}`，不含 `dog.jpg` 等测试数据），修复全新刷入后 `k40-qnn-classify.service` 因缺少脚本反复失败的问题；同时修复 `k40-backup` 在 `admin` 用户下 `list/status` 静默为空的问题（备份目录 `root:Users 0750`，归档仍为 `0600 root`，无权限时明确提示使用 `sudo`）。个人数据清理范围不变，所有清理只在电脑提取副本上进行，手机系统分区未被修改。
- **彻底清除个人数据**（只在电脑提取副本上清理，手机未被修改）：
  - WiFi 配置与密码、移动网络/APN 个人修改、NetworkManager 连接记录、DNS/主机名中的个人 IP；
  - 飞牛账号/远程访问/FN Connect 域名与 SSL 证书、trim 授权文件（`trim.lic`）、旧 device_id/machine_id 备份、旧 SSH 主机密钥；
  - 相册/媒体数据库与日志、PostgreSQL 个人数据、浏览器用户数据与第三方应用（DDNS-GO、fygo-browser、迅雷）及其用户/组/UI 入口；
  - Samba 个人共享（如相册、AI 模型目录）、自动挂载外接 U 盘共享记录、Samba 密码库/用户共享配置；
  - K40 控制面板中的配置备份记录与原件、短信/验证码/流量/温控/重启原因/充电与 UPS 等运行状态、`/root` 历史与备份、`/etc/issue` 中写死的 IP。
- **清除开发与测试残留**：QNN 测试图片/人脸样本/实验性 `libmclip_*.so`/venus 补丁备份、`server.py.bak-*` 等调试备份、旧 systemd 服务备份、`/etc/device_id.bak-*`、旧日志与缓存。
- **保留通用默认配置**：默认屏幕亮度 20%、UPS 充电上限/下限（70%–80%）及低电量策略、温控保护策略、自动 SMB 共享默认配置、移动数据守卫默认配置（不含任何个人号码或状态）。
- **首次开机重新生成身份**：自动生成新的 `/etc/device_id`、`/usr/trim/etc/machine_id` 与 SSH 主机密钥，并从本机基带分区读取 IMEI/EFS。


### 1. 启动镜像 `payload/boot-fnos-generic.img`

- 与 V1.0.0 相同的 Linux **7.2.2-alioth #43** 内核与通用 initramfs；
- initramfs 按 GPT `PARTLABEL=fnos_root` 查找并挂载根分区，不硬编码 `/dev/sda36`；
- 保留隐藏 Android 第二 UFS LUN 逻辑、USB NCM/ACM 救援 shell；
- 包含 Venus V4L2 视频编解码、Adreno 650/GMU、ath11k Wi-Fi、蓝牙、音频/触控、快充、SDX55M 基带、fnOS lockless md bitmap 兼容、相册写入权限等已验证驱动/补丁。

### 2. 系统盘 `payload/fnos-rootfs.tar.gz`（约 2.8 GB gzip / 约 7.0 GB 解压）

已清理个人隐私的 fnOS 系统快照（**不包含 `/vol1` 个人文件、照片、应用安装目录与日志**），并已内置全部修复：

- **底层**：Linux 7.2.2-alioth 内核模块、完整固件（Adreno 650、SDX55M 基带、ath11k/QCA6390、BT/音频/DSP 等）、移动网络/MHI/USB 网络/SSH/GPU 转码/相册权限/时区/启动优化服务。
- **已内置的系统修复（无需运行 BAT）**：
  - 电源键单击亮/熄屏、长按关机、亮屏自动熄屏；
  - CPU/GPU 型号与内存规格显示、资源管理进程列表修复；
  - UPS 充电上下限/低电量自动关机/USB 直供、右侧状态栏电量与供电状态；
  - 控制台固定标题（屏蔽 `adsprpcd_audiopd.service` 日志刷屏）；
  - 应用中心 `*-tpk` 权限修复、相册文件属主守护（回收站可正常删除）；
  - FN Connect `trim_nginx` `PrivateTmp=false` 修复 + 首次开机唯一设备 ID 初始化；
  - 四网 APN（Telecom/Unicom/Mobile/Broadnet 广电 cbnet）及 Web 移动网络页面四网显示；
  - 基带 5G 掉网 30 秒快速自愈；
  - zram 压缩 swap；Chromium 浏览器与 Let's Encrypt 正式证书环境。
- **AI 加速组件**：
  - `/opt/qnn`：Qualcomm QNN/Hexagon CDSP 运行时、人脸识别模型、CLIP 图文向量模型与服务脚本；MobileNetV2-12 8-bit 图像分类运行文件（`qnn_classify.py`、`libmobilenet_v2.so`、`imagenet_classes.txt`）已包含，测试图片与输出残留不打包；
  - `k40-qnn-face`、`k40-qnn-classify`、`k40-clip`、`qcom-stats-provider` 等 systemd 服务；
  - 系统设置/相册 AI 加速接入补丁、`qcom_stats/CDSP` 用户态采样、NPU 占用拖尾修复、相册模型 20GB 空间限制移除。
- **隐私清理**：
  - 原机 WiFi 配置与密码、NetworkManager leases/seen-bssids、`/var/lib/NetworkManager` 运行状态、`/etc/issue` 中的个人 IP 已移除；
  - `/root` 历史/备份、旧 SSH 主机密钥、旧 machine-id/device_id 备份、旧 FN Connect 证书/域名与 trim 授权文件（`trim.lic`）、trim-sac capabilities 中的旧 machineId 均已移除/重置；
  - 第三方应用 DDNS-GO、fygo-browser、迅雷及其用户/组/UI 入口与配置已移除；浏览器不保留任何用户配置；
  - 相册/媒体应用数据库与日志、PostgreSQL 个人数据（恢复为干净默认库）、Samba 密码库与个人共享、自动挂载 U 盘共享记录、upower 历史、共享链接、下载器配置、nginx 与系统日志均已清理；
  - K40 控制面板备份记录/原件、短信/验证码/流量/温控/重启原因/充电与 UPS 等状态文件、`/var/lib/containerd` 元数据已移除；保留通用 `ups-policy.json`、`thermal-policy.json`、`mobile-guard.json`、`smb-auto.json` 默认配置；
  - IMEI/EFS/射频校准（`/var/lib/rmtfs`、`/var/lib/mhi-efs`）为空，首次启动从本机分区重新读取；
  - QNN 测试/备份/示例图片（含人脸测试样本）、实验性 `libmclip_*.so` 与 venus 补丁备份已移除，仅保留运行时、ONNX 模型与依赖库。

### 3. 安装工具

- `tools/adb.exe` 及 DLL；
- `tools/arm64/busybox`、`precheck.sh`、`restore_rootfs.sh`、`write_boot.sh`。

---

## 五、安装后的联网与登录

- 有线/USB 网络：`usb0` 固定地址 `172.16.42.1/24`，可用于救援或直连电脑。
- 局域网访问：用手机当前局域网 IP 访问 `:5666` / `:5667`；可在路由器后台查看 IP。
- 默认账号：`admin`；默认密码：`admin1234567891011`。首次登录后请修改密码。
- 原机 WiFi 不会随包带入；进入系统后请自行连接你的 WiFi。
- 移动网络：rootfs 不携带任何人的 IMEI/EFS；首次启动由 `k40-rmtfs-seed.service` 从本机 `modemst1/modemst2/fsg/fsc/mdm1m9kefs1/2/3` 分区读取到 `/var/lib/rmtfs`。MHI 枚举可能需要 20~90 秒，请耐心等待；若仍无服务，检查 SIM 卡并重启系统。
- fnOS 授权文件与 machine-id 已重置，首次启动会自动生成唯一设备 ID；如页面提示激活/登录，请按页面提示操作。
- AI 模型与大体积资源默认位于 `/vol1`；全新存储池需在应用中心重新安装/下载相册 AI 模型，QNN 运行时与系统服务已在系统盘内置。

---

## 六、备份与回退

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

## 七、限制与注意事项

1. 本方案不会自动创建/扩容/格式化分区，也不会迁移 `/vol1` 数据。
2. 仅适用于 K40/alioth；不要刷到其他机型。
3. B 槽启动依赖 Recovery 组合键，正常开机可能进 fastboot。
4. 移动网络/5G 在部分地区需要等待自愈或手动重启；属于社区移植限制。
5. 手机长期插电做 NAS 时注意散热与电池安全；建议开启 UPS 充电上限/USB 直供并做好备份。
6. 资源管理中进程“硬盘读写”列显示 0/- 属内核限制；CPU/GPU 功耗与频率随温度动态变化。
7. 刷机包不包含任何人的私人文件；请勿公开分享你自己的 EFS/基带备份、WiFi 密码或 SSH 私钥。
8. 首次启动后建议修改默认密码并检查 fnOS 激活状态。
9. V1.0.0、V2.1.0 Release 及其附件保持不变；V2.2.0 为基于实机快照清理后的通用更新版刷机包。