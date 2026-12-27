# Redmi K40（alioth）飞牛 fnOS V2.3.2 完整刷机包说明

> 适用机型：Redmi K40 / K40 5G / POCO F3 / Mi 11X（代号 **alioth**，骁龙 870）
> 版本：**V2.3.2**（基于 V2.2.0 结构，由当前 K40 实机 fnOS 重新只读提取并彻底清除个人数据后制作；已内置全部最新修复与 AI 加速组件，**刷机后无需再运行 BAT**）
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

## 四、V2.3.2 刷机包内容

### 0. V2.3.2 主要变化

- **最新实机快照重新提取**：基于 2026-12-27 当前 K40 实机系统（已运行 Linux 7.2.2-alioth #44、修复后的 NUT、K40 触屏桌面）只读提取；所有清理与打包均只在电脑副本进行，手机系统、分区及正在运行的电池监测服务未被修改。
- **内核 #44：修复 PM8150B 充电驱动覆盖用户态 FCC 限流**：
  - 修复 `qcom_pm8150b_charger` 中 `smb5_thermal_work` / `hvdcp_work` 在电量跨 79%/80% 时把 FCC 覆盖为 4A / 1.8A 的问题；
  - 驱动记录用户态 FCC 上限并钳制内部热控/step_chg 目标，使 UPS 策略写入的 50–500mA 限流持续生效；
  - 解决充电电流 4A 脉冲、电池电压上冲至 4.49V、79%↔80% 抖动及 NUT `OL ↔ OL CHRG` 反复跳变。
- **NUT UPS 状态稳定性修复**：`k40-nut-ups` 增加充电状态 15 秒去抖与电压/电流 3 点中值滤波，消除 NUT 状态抖动与单点采样毛刺造成的假尖峰。
- **新增 K40 触屏桌面完整套件**：
  - K40 屏幕直接运行 fnOS Web 桌面（Weston DRM 合成器 + Chromium kiosk），支持触控、滑动、虚拟 26 键中英文键盘（候选栏加高、输入区自动上移）、九宫图案/6 位数字锁屏密码、最近任务清理返回桌面、桌面设置中自由启用/取消悬浮按钮（默认显示 IP）、右下角快捷操作等；
  - `k40-desktop-gate` / `k40-desktop-mode` 启动门控：默认 `combo` 模式在 fnOS logo/IP 界面等待手动按击 **音量上、音量上、音量下、音量下** 后启动桌面，也可在控制面板/桌面设置中切换 `auto`（开机自动）或 `off`（关闭桌面）；
  - 电脑提取副本中已清除桌面 Chromium 浏览器配置、Cookie/缓存、桌面设置与锁屏密码、日志和阶段备份，仅保留桌面程序与通用默认配置。
- **彻底清除个人数据（仅电脑提取副本）**：
  - 全部移除 DDNS-GO、fygo-browser（浏览器）、迅雷、相册/媒体 `@appdata` 运行数据、相册数据库/索引/回收站、PostgreSQL 数据并恢复干净默认库；
  - 移除飞牛账号/远程与 FN Connect 域名证书、`trim.lic`、旧 machine_id/device_id 备份与旧 SSH 主机密钥；重新生成设备本地 TLS 证书、本地 CA 与 RSA 密钥对；
  - 清除个人 Wi-Fi/APN/NetworkManager 配置、NetworkManager 状态、DHCP 租约、Samba 个人共享与密码库、upower/rmtfs/mhi-efs 运行状态；
  - 清除 K40 控制面板备份记录/原件及短信/验证码/流量/温控/UPS/重启原因等全部运行状态；清除桌面 Chromium 配置与桌面阶段日志/备份；
  - 清除 nginx 缓存、`minidlna.conf` 历史个人局域网 IP 并重置为本地地址、轮换 `cloud_storage_dav` 本地 `jwt_secret`；
  - 清除 QNN 测试图片/样本/输出/备份/实验性 `libmclip_*.so`/venus 备份/`__pycache__`；
  - **清除电池监测脚本与数据**：副本中不包含 `k40-battery-audit-6h` / `k40-battery-audit-12h` 可执行文件、systemd 单元、启用软链、`/var/lib/k40-battery-audit-*` 数据目录及任何引用。
- **保留 V2.3.1 全部修复**：
  - 统一由 fnOS 原生 `ssh.service` 监听 22 端口，移除冲突的 `k40-ssh.service`，首次启动自动生成新 SSH 主机密钥；
  - K40 控制面板服务端/前端全部补齐操作令牌校验，性能模式仅调整 CPU/GPU 频率，恢复 UPS 规则自定义项与右侧快捷信息栏，前端 `www-patch` 丢失自动恢复；
  - `k40-smb-auto`、`k40-vol00-perms` 仅处理 USB 总线路径（含 `/usb` 且不含 `ufshc`），不影响 `/vol1` 原生共享；
  - 保留 QNN 人脸/分类与 CLIP 服务，修复 8100/8099/8101 运行时与 MobileNetV2 分类文件。
- **保留通用默认配置**：默认屏幕亮度 20%、UPS 充电区间 70%–80% 与低电量策略、温控保护策略、自动 SMB 共享配置、移动数据守卫配置、桌面默认 `combo` 启动模式与锁屏默认状态（不含任何个人密码或设置）。


### 1. 启动镜像 `payload/boot-fnos-generic.img`

- Linux **7.2.2-alioth #44** 内核（含 PM8150B FCC 用户上限修复）与 V2.3.1 通用 initramfs/dtb；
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
- **K40 触屏桌面组件**：`/usr/local/share/k40-desktop`、`/usr/local/bin/k40-desktop-*`、`k40-desktop.service` / `k40-desktop-browser.service` / `k40-desktop-gate.service`；默认 `/etc/k40-desktop/boot-mode=combo`（在 fnOS logo 界面按音量上/上/下/下启动桌面）；用户浏览器配置、桌面设置、锁屏密码与日志已清空。
- **AI 加速组件**：
  - `/opt/qnn`：Qualcomm QNN/Hexagon CDSP 运行时、人脸识别模型、CLIP/MobileCLIP ONNX CPU 模型与依赖库、MobileNetV2-12 8-bit 图像分类运行时（`qnn_classify.py`、`libmobilenet_v2.so`、`imagenet_classes.txt`）均已包含；测试图片、样本、输出残留与实验性 `libmclip_*.so` 不打包；
  - `k40-qnn-face`、`k40-qnn-classify`、`k40-clip`、`qcom-stats-provider` 等 systemd 服务；
  - 系统设置/相册 AI 加速接入补丁、`qcom_stats/CDSP` 用户态采样、NPU 占用拖尾修复、相册模型 20GB 空间限制移除。
- **隐私清理**：
  - 原机 WiFi 配置与密码、NetworkManager leases/seen-bssids、`/var/lib/NetworkManager` 运行状态、`/var/lib/dhcp` 租约、`/etc/issue` 中的个人 IP、`minidlna.conf` 历史局域网 IP 已移除；
  - `/root` 历史/备份、旧 SSH 主机密钥、旧 machine-id/device_id 备份、旧 FN Connect 域名证书与 trim 授权文件（`trim.lic`）均已移除/重置；设备本地 TLS/CA/RSA 证书密钥已重新生成，不含原机密钥材料；
  - 第三方应用 DDNS-GO、fygo-browser、迅雷及其用户/组/UI 入口与配置已移除；Chromium 浏览器及 K40 桌面内置 Chromium 不保留任何用户配置、Cookie、缓存、桌面设置或锁屏密码；
  - 相册/媒体应用数据库与日志、PostgreSQL 个人数据（恢复为干净默认库）、Samba 密码库与个人共享、自动挂载 U 盘共享记录、upower 历史、共享链接、下载器配置、nginx 与系统日志均已清理；
  - K40 控制面板备份记录/原件、短信/验证码/流量/温控/重启原因/充电与 UPS 等状态文件、`/var/lib/containerd` 元数据、`cloud_storage_dav` 旧本地密钥已移除/轮换；保留通用 `ups-policy.json`、`thermal-policy.json`、`mobile-guard.json`、`smb-auto.json` 默认配置；
  - 电池监测临时脚本、systemd 服务、启用软链与全部采集数据已从副本彻底移除；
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
9. V1.0.0、V2.1.0、V2.2.0 Release 及其附件保持不变；V2.3.2 为基于最新实机快照清理后的通用更新版刷机包（含 V2.3.1 修复、K40 触屏桌面、#44 内核与 NUT 稳定性修复）。