# Redmi K40（alioth）飞牛 fnOS 移植与全套修复

[![English](https://img.shields.io/badge/README-English-blue)](README_EN.md)

将 **飞牛 fnOS** 移植到 **Redmi K40 / K40 5G / POCO F3 / Mi 11X（代号 alioth，骁龙 870）** 的非官方社区项目。仓库包含：

- **V3.2.0 完整刷机包（最新）**：基于 2027-01-01 K40 实机 fnOS 重新只读提取并在电脑副本清理个人数据，内置到 **Linux 7.2.2-alioth #16** 的全部累计更新：内核 #16（Issue #5 jbd2/ufshcd/md-llbitmap 写回修复）、恢复 OTG 切换、四路摄像头（IMX582/S5K3T2/S5K5E9/IMX355 + DW9800 自动对焦）与桌面相机、桌面电话/短信与双向通话/短信、呼叫音频与 IMSD 承载、GPS 双通道定位（`/location` + gpsd）、NFC 与传感器接入、Venus 转码 v2 加固与 NPU 核验、`nmbd` 超时修复、第三方应用保留并清空个人数据等，刷机后**无需再运行 BAT**
- **V3.2.0 内核源码包（同步上传）**：`K40-fnOS-V3.2.0-kernel-source-7.2.2-alioth-16.tar.gz`，包含完整 Linux 7.2.2-alioth #16 源码、最终 `.config`、`config-7.2.2-alioth-16`、`README-内核源码说明.txt` 与 `K40-patches-v3/` 补丁/配套归档
- **V3.2.0 USB 驱动补全 BAT（可选补充）**：`K40-V3.2.0-USB驱动补全.bat`（38,025,318 bytes，SHA256 `f9b99d4dc1f313ac477c548decd52727fb9fb05f764af1314edae42afda1001c`），单个 BAT 自包含 118 个 USB 驱动模块与 110 个固件，为已刷 V3.2.0 的手机补全 USB 有线/无线网卡、存储文件系统与光驱、HID/键鼠/手柄/数位板、转串口、音频/MIDI、UVC 采集、蓝牙、打印机、WWAN、Xbox 手柄、USBTMC 仪器与 DisplayLink 内核驱动
- **V3.1.0 完整刷机包与 #49 内核源码（历史）**：`K40-fnOS-V3.1.0-flashpkg.zip.001/.002` 与 `K40-fnOS-V3.1.0-kernel-source-7.2.2-alioth-49.tar.gz`；V3.2.0 已包含 V3.1.0 全部功能与修复
- **V3.0.0 完整刷机包与 #48 内核源码（历史）**：`K40-fnOS-V3.0.0-flashpkg.zip.001/.002` 与 `K40-fnOS-V3.0.0-kernel-source-7.2.2-alioth-48.tar.gz`
- **V2.3.2 可选桌面终端补丁（v1.0，历史）**：为 V2.3.2 触屏桌面追加“终端”应用；V3.2.0 / V3.1.0 / V3.0.0 已内置终端及键盘修复
- **V2.3.2 / V2.2.0 / V2.1.0 / V1.0.0 旧版刷机包**：Release、tag 与附件原样保留
- 隐私清理与首次开机自初始化脚本（唯一设备 ID、SSH 主机密钥、本机 modem 数据）
- 详细的中英文刷机、功能、限制与 FAQ 文档

> **最新版本**：**V3.2.0**（2027-01-01）—— 在 V3.1.0 基础上累计新增内核 #16（Issue #5 重启修复）、恢复 OTG 模式切换、四路摄像头与桌面相机（四摄切换/对焦/实时预览）、桌面电话/短信、双向通话语音与 IMSD、GPS 双通道定位、NFC、传感器自动亮度/旋转、Venus 转码 v2 加固与 NPU 核验、`nmbd` 超时修复，并基于 2027-01-01 实机快照重新提取清理 rootfs；同步上传 #16 内核源码包、修订版刷机说明、更新说明与关键功能实现路径说明。V3.1.0、V3.0.0、V2.3.2、V2.2.0、V2.1.0 与 V1.0.0 Release 及文件保持不变。
>
> **状态**：社区实验性移植，基于 fnOS 1.2.1011 / Linux 7.2.2-alioth #16 测试。刷机有风险，请先备份并自行承担风险。
>
> **默认登录**：`admin` / `admin1234567891011`（首次登录后请立即修改）
> **Web 管理**：`http://<手机IP>:5666` 或 `http://<手机IP>:5667`

---

## 文档导航

| 文档 | 内容 |
|---|---|
| [V3.2.0 发布说明](docs/V3.2.0-RELEASE.md) | **自 V3.1.0 以来的累计更新（16 条）**、下载文件与校验值、#16 内核源码包说明 |
| [V3.2.0 关键功能实现路径说明](docs/V3.2.0-IMPLEMENTATION.md) | 四路摄像头、移动网络、双向通话、双向短信、GPS 定位等关键功能实现路径与设计思路 |
| [V3.1.0 发布说明](docs/V3.1.0-RELEASE.md) | 历史版本：相对 V3.0.0 的累计更新（30 条）、下载文件与校验值、#49 内核源码包说明 |
| [V3.0.0 发布说明](docs/V3.0.0-RELEASE.md) | 历史版本：相对 V2.3.2 的累计更新（39 条）、下载文件与校验值、#48 内核源码包说明 |
| [V2.3.2 发布说明](docs/V2.3.2-RELEASE.md) | 历史版本：相对 V2.2.0 的累计更新、下载文件与校验值 |
| [桌面终端补丁 v1.0](docs/PATCH-TERMINAL.md) / [English](docs/PATCH-TERMINAL_EN.md) | **V2.3.2 可选补丁（历史）**：为 V2.3.2 触屏桌面增加“终端”应用，含安装、校验、回滚说明 |
| [V2.2.0 发布说明](docs/V2.2.0-RELEASE.md) | 历史版本：相对 V2.1.0 的更新内容 |
| [刷机说明](docs/FLASHING.md) / [English](docs/FLASHING_EN.md) | 分区准备、TWRP 刷机步骤、A/B 槽启动、回退 |
| [功能与补丁说明](docs/FEATURES.md) / [English](docs/FEATURES_EN.md) | 电源键、CPU/GPU/内存显示、进程修复、UPS 充电与直供、右侧状态栏、控制台固定标题、应用中心权限修复、FN Connect 修复、基带快速自愈 |
| [注意事项与限制](docs/LIMITATIONS.md) / [English](docs/LIMITATIONS_EN.md) | 已知限制、兼容性、隐私、功耗、升级注意事项 |
| [常见问题 FAQ](docs/FAQ.md) / [English](docs/FAQ_EN.md) | 无法开机、移动网络、切回 Android、升级失效、报错处理 |
| [源码构建](docs/BUILD.md) / [English](docs/BUILD_EN.md) | BAT 构建、boot 镜像构建、rootfs 隐私清理与打包 |
| [校验值](docs/CHECKSUMS.md) | Release 文件 SHA256 |

---

## 发布文件与下载

构建好的二进制发布在 **Releases**：

### V3.2.0（最新，实机快照清理 + #16 内核 + 四摄/通话/短信/GPS/NFC）

| 文件 | 说明 |
|---|---|
| `K40-fnOS-V3.2.0-flashpkg.zip.001` + `.002` | V3.2.0 完整刷机包（> 2 GiB，按 GitHub 限制拆分；合并后 3,644,328,011 bytes） |
| `K40-fnOS-V3.2.0-kernel-source-7.2.2-alioth-16.tar.gz` | **#16 内核源码包**：完整 Linux 7.2.2-alioth 源码、最终 `.config`、`config-7.2.2-alioth-16`、`K40-patches-v3/`（含 #16 Issue #5 写回修复、OTG DTS 补丁）与说明 |
| `刷机说明.md` | 最新修订版完整刷机说明：分区准备、TWRP 刷机步骤、启动槽位、主要更新、联网登录、备份回退与限制 |
| `V3.2.0-更新说明.md` | 自 V3.1.0 以来 16 项累计更新、实现路径与验证摘要 |
| `关键功能实现路径说明.md` | 摄像头、移动网络、双向通话、双向短信、GPS 定位等关键功能实现路径与设计思路 |
| `V3.2.0-下载与合并说明.txt` | 分卷合并、SHA256 校验与首次启动说明 |
| `K40-V3.2.0-USB驱动补全.bat` | **V3.2.0 可选 USB 驱动补全 BAT**（Release 附件名 `K40-V3.2.0-USB-drivers-supplement.bat`，38,025,318 bytes，SHA256 `f9b99d4dc1f313ac477c548decd52727fb9fb05f764af1314edae42afda1001c`）：自包含 118 个模块 + 110 个固件，补全 USB 网卡、WiFi、文件系统/光驱、HID、串口、音频、视频、蓝牙、打印机、WWAN、手柄、USBTMC 与 DisplayLink 内核驱动 |
| `V3.2.0-USB驱动补全说明.md` | 上述 BAT 的用途、覆盖设备清单、使用方法、验证记录与限制说明 |
| `SHA256SUMS.txt` | V3.2.0 发布文件校验值（含合并后完整 zip、两个分卷、内核源码包与包内 payload） |

**合并拆分包（Windows CMD）：**

```bat
copy /b K40-fnOS-V3.2.0-flashpkg.zip.001 + K40-fnOS-V3.2.0-flashpkg.zip.002 K40-fnOS-V3.2.0-flashpkg.zip
```

合并后解压，双击 `K40-fnOS-V3.2.0-刷机包\安装飞牛.bat` 即可；首次开机自动完成唯一设备 ID、SSH 主机密钥、本机 modem 数据初始化，**不需要再运行 BAT**。默认启动模式为桌面 `combo`：开机停在 fnOS logo + IP 界面，亮屏时按 **音量上、音量上、音量下、音量下** 进入触屏桌面。

V3.2.0 汇总了 V3.1.0 之后的 16 条更新，包括内核 #16（Issue #5 写回修复）、OTG 模式切换、四路摄像头与桌面相机、电话/短信、双向通话语音与 IMSD、GPS 双通道定位、NFC、传感器、Venus 转码加固、NPU 核验、`nmbd` 修复与第三方应用保留；完整内容、校验值与 #16 内核源码包说明见 [V3.2.0 发布说明](docs/V3.2.0-RELEASE.md)，实现路径见 [关键功能实现路径说明](docs/V3.2.0-IMPLEMENTATION.md)。

### V3.1.0（历史版本，Release / tag / 附件原样保留）

| 文件 | 说明 |
|---|---|
| `K40-fnOS-V3.1.0-flashpkg.zip.001` + `.002` | V3.1.0 完整刷机包（> 2 GiB，按 GitHub 限制拆分） |
| `K40-fnOS-V3.1.0-kernel-source-7.2.2-alioth-49.tar.gz` | **#49 内核源码包**：完整 Linux 7.2.2-alioth 源码、最终 `.config`、`config-7.2.2-alioth-49`、`K40-patches-v3/` 9 个补丁/配套归档与说明 |
| `SHA256SUMS.txt` | V3.1.0 发布文件校验值（含合并后完整 zip、两个分卷与内核源码包） |

**合并拆分包（Windows CMD）：**

```bat
copy /b K40-fnOS-V3.1.0-flashpkg.zip.001 + K40-fnOS-V3.1.0-flashpkg.zip.002 K40-fnOS-V3.1.0-flashpkg.zip
```

合并后解压，双击 `K40-fnOS-V3.1.0-刷机包\安装飞牛.bat` 即可；首次开机自动完成唯一设备 ID、SSH 主机密钥、本机 modem 数据初始化，**不需要再运行 BAT**。默认启动模式为桌面 `combo`：开机停在 fnOS logo + IP 界面，亮屏时按 **音量上、音量上、音量下、音量下** 进入触屏桌面。

V3.1.0 汇总了 V3.0.0 之后的 30 条更新，包括内核 #49（GPIO 代理内建、修复 Arch Linux 声卡）、系统状态 Wi-Fi/移动网络、控制中心长按 1.2 秒跳转、CPU/GPU 状态统一、截屏/录屏悬浮条、音频增益、本地兼容转码与多应用播放修复、输入法修复、5V/2A 10W 充电修复、温控权重与阈值调整、转码缓存 7 天清理等；完整内容、校验值与 #49 内核源码包说明见 [V3.1.0 发布说明](docs/V3.1.0-RELEASE.md)。

### V3.0.0（历史版本，Release / tag / 附件原样保留）

| 文件 | 说明 |
|---|---|
| `K40-fnOS-V3.0.0-flashpkg.zip.001` + `.002` | V3.0.0 完整刷机包（> 2 GiB，按 GitHub 限制拆分） |
| `K40-fnOS-V3.0.0-kernel-source-7.2.2-alioth-48.tar.gz` | **#48 内核源码包**：完整 Linux 7.2.2-alioth 源码、最终 `.config`、`K40-patches-v3/` 7 个补丁与说明 |
| `SHA256SUMS.txt` | V3.0.0 发布文件校验值（含合并后完整 zip、两个分卷与内核源码包） |

**合并拆分包（Windows CMD）：**

```bat
copy /b K40-fnOS-V3.0.0-flashpkg.zip.001 + K40-fnOS-V3.0.0-flashpkg.zip.002 K40-fnOS-V3.0.0-flashpkg.zip
```

合并后解压，双击 `K40-fnOS-V3.0.0-刷机包\安装飞牛.bat` 即可；首次开机自动完成唯一设备 ID、SSH 主机密钥、本机 modem 数据初始化，**不需要再运行 BAT**。默认启动模式为桌面 `combo`：开机停在 fnOS logo + IP 界面，亮屏时按 **音量上、音量上、音量下、音量下** 进入触屏桌面。

V3.0.0 汇总了 V2.3.2 之后的全部 39 条更新，包括内核 #46/#47/#48、FT8756 触摸修复、GPU 硬件渲染与 90/120Hz、桌面应用与交互完善、性能/监控优化等；完整内容、校验值与 #48 内核源码包说明见 [V3.0.0 发布说明](docs/V3.0.0-RELEASE.md)。

### V2.3.2（旧版，Release / tag / 附件原样保留）

| 文件 | 说明 |
|---|---|
| `K40-fnOS-V2.3.2-flashpkg.zip.001` + `.002` | V2.3.2 完整刷机包（> 2 GiB，按 GitHub 限制拆分） |
| `SHA256SUMS.txt` | V2.3.2 发布文件校验值 |
| `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip` | **可选补丁**：为 V2.3.2 触屏桌面增加“终端”应用（不重刷、不重启手机，可一键回滚） |
| `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip.sha256` | 可选补丁 SHA256 校验文件 |

**合并拆分包（Windows CMD）：**

```bat
copy /b K40-fnOS-V2.3.2-flashpkg.zip.001 + K40-fnOS-V2.3.2-flashpkg.zip.002 K40-fnOS-V2.3.2-flashpkg.zip
```

合并后解压，双击 `K40-fnOS-V2.3.2-刷机包\安装飞牛.bat` 即可；首次开机自动完成唯一设备 ID、SSH 主机密钥、本机 modem 数据初始化，**不需要再运行 BAT**。默认启动模式为桌面 `combo`：开机停在 fnOS logo + IP 界面，亮屏时按 **音量上、音量上、音量下、音量下** 进入触屏桌面。

详细更新内容、已知限制与校验值见 [V2.3.2 发布说明](docs/V2.3.2-RELEASE.md)。可选桌面终端补丁的下载、校验、安装与回滚步骤见 [桌面终端补丁文档](docs/PATCH-TERMINAL.md)。

### V2.2.0（旧版，Release / tag / 附件原样保留）

| 文件 | 说明 |
|---|---|
| `K40-fnOS-V2.2.0-flashpkg.zip.001` + `.002` | V2.2.0 完整刷机包（已内置 V2.2.0 全部修复、QNN/AI 组件与控制面板） |
| `SHA256SUMS.txt` | V2.2.0 发布文件校验值 |

**合并 V2.2.0 拆分包（Windows CMD）：**

```bat
copy /b K40-fnOS-V2.2.0-flashpkg.zip.001 + K40-fnOS-V2.2.0-flashpkg.zip.002 K40-fnOS-V2.2.0-flashpkg.zip
```

详见 [V2.2.0 发布说明](docs/V2.2.0-RELEASE.md)。

### V2.1.0（旧版，Release / tag / 附件原样保留）

| 文件 | 说明 |
|---|---|
| `K40-fnOS-V2.1.0-flashpkg.zip.001` + `.002` | V2.1.0 完整刷机包（已内置 V2.1.0 全部修复与 QNN/AI 加速组件） |
| `SHA256SUMS.txt` | V2.1.0 发布文件校验值 |

**合并 V2.1.0 拆分包（Windows CMD）：**

```bat
copy /b K40-fnOS-V2.1.0-flashpkg.zip.001 + K40-fnOS-V2.1.0-flashpkg.zip.002 K40-fnOS-V2.1.0-flashpkg.zip
```

详见 [V2.1.0 发布说明](docs/V2.1.0-RELEASE.md)。

### V1.0.0（旧版，附件保持不变）

| 文件 | 说明 |
|---|---|
| `K40-fnOS-flashpkg.zip.001` + `.002` | V1.0.0 完整刷机包（需要刷后运行 BAT 安装修复） |
| `K40-fnOS-allinone-fixes.bat` | V1.0.0 配套一键修复设置脚本（Windows） |
| `SHA256SUMS.txt` | V1.0.0 发布文件校验值 |

**合并 V1 拆分包（Windows CMD）：**

```bat
copy /b K40-fnOS-flashpkg.zip.001 + K40-fnOS-flashpkg.zip.002 K40-fnOS-flashpkg.zip
```

---

## 快速开始

1. **准备分区**：解锁 Bootloader，在 TWRP/分区工具中手动创建 `fnos_root`（ext4，建议 ≥ 24 GiB，最低 12 GiB）与 `fnos_vol`（存储池用）。刷机包**不会自动分区或格式化**。
2. **进入 TWRP**：手机关机后进入 TWRP Recovery，连接 USB，确认电脑 `adb devices` 能识别。
3. **刷入 fnOS**：解压合并后的刷机包，运行 `安装飞牛.bat`，选择 A 或 B 槽并二次确认，输入 `YES` 开始写入。脚本会自动备份目标槽位原 boot。
4. **启动**：A 槽通常正常开机进入 fnOS；B 槽关机后长按 **音量上 + 电源键** 走 Recovery 路径启动。
5. **登录**：访问 `http://<手机IP>:5666`，使用默认账号 `admin` / `admin1234567891011` 登录，立即修改密码并连接自己的 WiFi。
6. **创建存储池**：在 fnOS【存储空间】中用 `fnos_vol` 创建存储池。
7. **V3.2.0 / V3.1.0 / V3.0.0 / V2.3.2 / V2.2.0 / V2.1.0 用户**：无需额外操作，全部修复、AI 组件与新增服务已在刷机包内预置。V3.2.0 / V3.1.0 / V3.0.0 默认进入 `combo` 桌面启动门控：亮屏时按 **音量上、音量上、音量下、音量下** 进入触屏桌面，也可在 K40 控制面板或桌面设置中改为开机自动/关闭桌面。V1.0.0 用户（或升级 fnOS 后需要恢复补丁时）在 Windows 运行 `K40-fnOS-allinone-fixes.bat`，输入 K40 局域网 IP、用户名（默认 admin）和密码即可（V3.2.0 / V3.1.0 / V3.0.0 / V2.3.2 已内置 `k40-fnos-guard`，升级后可自动/手动校验并修复 K40 适配项）。

详细步骤见 [刷机说明](docs/FLASHING.md)。

---

## 功能一览

### 刷机包底层支持

- **Linux 7.2.2-alioth #16** 内核 + 通用 initramfs（#16 集成 Issue #5 的 jbd2 checkpoint/ufshcd/md-llbitmap 写回修复；恢复 OTG DTS；四摄、传感器与 NFC 模块同步；延续 #46 充电再使能与 UPS 滞回、#47 日志/性能统计与 USB 网卡驱动扩展、#48 FT8756 触摸修复、#49 GPIO 代理内建与 Arch Linux 声卡修复）：按 GPT `PARTLABEL=fnos_root` 查找根分区，不硬编码设备号。
- **GPU**：Adreno 650/GMU 固件、Venus V4L2 硬件编解码（`venus-core/dec/enc`）。
- **无线**：ath11k/QCA6390 Wi-Fi、蓝牙固件与驱动。
- **移动网络**：SDX55M 基带固件、MHI/ESOC/rmtfs/mhi_wwan、ModemManager 适配、5G/4G 自愈脚本。
- **其他**：四路摄像头（libcamera 软 ISP + DW9800 对焦）、NFC（NXP SN100T）、传感器（SLPI/HexagonRPCD/iio-sensor-proxy）、桌面电话/短信与通话音频（q6voice/CS-Voice + IMSD）、GPS 双通道定位（`/location` + gpsd）、音频/功放、屏幕/触控、电池/快充、USB 网络、SSH、USB OTG、fnOS lockless md bitmap 兼容、相册写入权限修复。
- **隐私清理**：不携带原机 WiFi 密码、SSH 密钥、IMEI/EFS/基带校准、相册数据库、日志或个人文件；首次开机自动用**本机** modem 分区生成 `/var/lib/rmtfs`，并重新生成 SSH 主机密钥和 machine-id。

### V3.2.0 新增功能（相对 V3.1.0，16 条）

- **内核与启动**：#16 集成 Issue #5 修复（jbd2 checkpoint 按 `nr_to_scan` 精确扫描；ufshcd 等待前 `TASK_UNINTERRUPTIBLE`；md-llbitmap 超时 `wake_up()`）；设备树恢复 OTG `dr_mode="otg"; usb-role-switch`，`net → host → net` 验证通过；通用启动镜像随 #16 内核与当前 DTB 重制。
- **桌面、通信与交互**：自研桌面新增电话/短信应用（短信双向收发、号码归一聚合会话、长按二次确认删除、新短信自动刷新并接入灵动岛；通话拨号/接听/挂断/记录与自动启停语音路由）；`k40-voice-audio` 配置 WCD9380 主/副麦、`TERT_TDM_RX Voice Mixer CS-Voice` 与 `hw:0,1` 保持 Q6Voice/CVP 链路；`k40-imsd.py` 提供最小 IMSD（QRTR service 770）IMS 承载；SLPI/HexagonRPCD/iio-sensor-proxy 接入自动亮度与自动旋转；NFC NXP SN100T 接入控制中心磁贴并只读读卡验证。
- **四路摄像头**：IMX582 主摄、S5K3T2 前置（主线 v6 驱动移植）、S5K5E9 微距、IMX355 超广角全部 probe/出帧，DW9800 VCM 对比度对焦；libcamera 0.5.2 软 ISP + `k40-cam-stream` 常驻流，桌面四摄切换/拍照/实时预览，优化亮度/偏色/顺时针旋转、目标 30fps 与实时延迟显示。
- **定位与媒体**：SDX55M QMI LOC 初始化修复，`/location` JSON 与控制中心定位开关 + `k40-gps-bridge`/gpsd 双通道对外定位；Venus 硬件转码 `k40-venc-fix.so` v2 加固（LRU/锁/生命周期钩子）并通过 6 分片 HLS 验证，NPU MobileNetV2/SCRFD+MobileFaceNet 链路复测正常。
- **系统维护与镜像**：修复 `nmbd` 开机超时；DDNS-GO、fygo-browser、xunlei 三个第三方应用本体保留且应用数据清空、自包含到 `/usr/local/apps/@app*`；彻底清理个人数据并重置身份/密钥/证书；基于 2027-01-01 实机重新提取、清理并重打包 rootfs 与通用 boot，同步上传 #16 内核源码包及 `刷机说明.md`、`V3.2.0-更新说明.md`、`关键功能实现路径说明.md`。

完整 16 条更新说明、校验值与 #16 内核源码包说明见 [V3.2.0 发布说明](docs/V3.2.0-RELEASE.md)，关键功能实现路径见 [关键功能实现路径说明](docs/V3.2.0-IMPLEMENTATION.md)。

### V3.1.0 新增功能（历史，相对 V3.0.0，30 条）

- **内核与启动**：#49 保留 `speaker-amp@40/41` 的 `reset-gpios = <&tlmm 114 GPIO_ACTIVE_HIGH>`，将 `CONFIG_GPIO_SHARED_PROXY` 改为 `=y` 内建 `gpio-shared-proxy`，修复 Arch Linux 缺少模块导致 CS35L41 探测失败与无声；`systemd-modules-load` 失败单元清零；USB DHCP 不再阻塞开机；Arch 启动项清理。
- **桌面与交互**：系统状态新增完整 Wi-Fi（开关/扫描/连接/断开/已保存/忘记/隐藏网络）与移动网络板块（数据开关/注册/运营商/制式/信号/IPv4/重连/重启基带/5G/4G 优先/APN）；控制中心 Wi-Fi 与移动网络磁贴长按 **1.2 秒** 跳转对应设置；CPU/GPU 状态统一显示占用百分比 + 整数温度，新增 CPU 占用悬浮钮；新增保持亮屏、电池与充电详情卡片、充电功率悬浮钮、自定义壁纸、系统状态快捷导航与布局备份恢复；截屏/录屏半透明悬浮条全屏任意位置可拖动，录屏支持暂停/继续/停止且暂停不计入时长；截图 1 秒延迟静默、录屏 3 秒倒计时可取消；桌面 CPU 占用优化。
- **音频**：新增 `k40-audio-init` 等待声卡注册并配置 `TERT_TDM_RX_0 Audio Mixer MultiMedia1` 路由，CS35L41 `LCV/RCV Digital PCM` 817 → 865（+6dB）；删除控制中心旧提示，移除旧 `/etc/asound.conf`。
- **媒体播放与输入法**：新增 ffprobe 兼容性判定与 `/media-info`、`/media-prepare`、`/media-photo-info`、`/v-stream-proxy`、`/media-audio-prepare` 接口，HEVC Main10 4K 视频转 H.264+AAC 兼容缓存（libx264，1080p），相册/影视/飞牛 fnOS 文件管理播放全部修复；跨应用媒体隔离避免音频竞态与串音；输入法桥接覆盖所有子 frame，修复相册/影视/飞牛 fnOS 输入框无法唤起虚拟键盘。
- **充电与温控**：`k40-ups-policy` 识别 DCP/CDP 自动设置 FCC=1.8A 并同步 `restore_current`，修复 5V/2A 10W 充电器只按 900mA 充电；温控权重 CPU 20% / GPU 20% / 电池 20% / 主板 15% / 基带 10% / 充电 IC 10% / Wi-Fi 5%；加权阈值限制 **50℃**、强制 **58℃**、重启 **66℃**；单模块基带 73/83/91、Wi-Fi 70/80/90、主板 67/77/87 各下调 5℃；温控通知改用 `last_trigger` 触发快照，不再显示已回落温度。
- **系统维护与镜像**：新增 `k40-media-cache-clean` 每天 00:00 清理 `/var/cache/k40-media/` 中超过 7 天的文件；应用中心增加 `k40_nperm_shim.so` `LD_PRELOAD` 兼容 drop-in；新增 `/etc/sudoers.d/k40-admin`；基于 2026-12-30 实机重新只读提取并清理 rootfs，使用 #49 内核重打包通用 boot，保留全部应用本体与通用默认配置。

完整 30 条更新说明、校验值与内核源码包说明见 [V3.1.0 发布说明](docs/V3.1.0-RELEASE.md)。

### V3.0.0 新增功能（历史，相对 V2.3.2，累计 39 条）

- **内核 #46/#47/#48**：PM8150B 新增 `device/recharge` 再使能节点与 UPS 充电滞回；QRTR 日志降级、补齐 `/proc/<pid>/io` 与 `qcom-cpufreq-hw` icc 回退；新增 `cdc_mbim`/`huawei_cdc_ncm` 等 USB 网卡驱动；FT8756 触摸驱动修复 CRC 回退、无效触点过滤与抬手槽位释放。
- **桌面 GPU 渲染与显示**：Weston 切换 Mesa/freedreno 硬件渲染、Chromium 启用 ANGLE GL/GPU rasterization/zero-copy；`repaint-window=1ms` 与 `Nice=-10` 优化触控响应；桌面设置新增 **90/120Hz** 刷新率；状态栏/锁屏按挖孔居中避让；修复 GPU 占用显示。
- **桌面功能与应用**：16 宫格主屏、全部应用抽屉与全局搜索、图标/Dock 拖动排序与锁定、Dock 电源按钮、**底部导航栏顺序设置**（键盘位置不变）、控制中心升级；新增便签、时钟/日历（农历/万年历）、计算器、剪贴板、传输任务、截屏录屏应用；支持分屏/小窗、浏览器完善、虚拟键盘与输入法桥接、终端键盘问题修复、通知中心完善与界面可读性优化。
- **性能、监控与镜像重制**：降低桌面后台轮询、Chromium 缓存优化、日志与备份自动清理、旧库与磁盘空间清理、启动依赖整理、首次启动服务恢复；基于 2026-12-28 实机重新只读提取并清理根文件系统，使用 #48 内核重打包通用 boot，保留全部应用本体与通用默认配置。
- **内核源码同步上传**：Release 附 `K40-fnOS-V3.0.0-kernel-source-7.2.2-alioth-48.tar.gz`（完整 Linux 7.2.2-alioth 源码 + `.config` + `K40-patches-v3/` 7 个补丁）。

完整 39 条更新说明、校验值与内核源码包说明见 [V3.0.0 发布说明](docs/V3.0.0-RELEASE.md)。

### V2.3.2 新增功能（相对 V2.2.0，历史）

- **K40 触屏桌面完整套件**：tty1 上 Weston + Chromium kiosk 直接运行 fnOS 桌面与控制中心，支持主屏应用、最近任务、4 套主题、桌面设置、可开关悬浮钮（默认显示本机 IP）、内置离线拼音 26 键中英文虚拟键盘、九宫图案/6 位密码锁屏；支持 `combo`（默认，fnOS logo 界面按 **音量上、音量上、音量下、音量下** 启动）/`auto`/`off` 三态启动门控，桌面设置与 K40 控制面板共用同一配置；另提供独立桌面安装包 v1.1.1。
- **电源键与熄屏修复**：`k40-powerkey` 改用 DRM DPMS 正式熄屏并保留背光/`fb_blank` 降级，记录 `off_seq` 熄屏事件供桌面预锁；桌面模式下释放 DRM 给 Weston，仅控制背光并关闭自动熄屏。
- **Linux #44 内核与 NUT/UPS 稳定性**：修复 `qcom_pm8150b_charger` 在 79%/80% 边界把 FCC 覆盖为 4A/1.8A 的问题，新增用户态 FCC 上限约束；`k40-nut-ups` 增加充电状态 15 秒去抖与 3 点中值滤波，消除高电流脉冲和 `OL ↔ OL CHRG` 抖动。
- **控制面板新增与安全加固**：新增 AI 加速、系统监控/诊断导出、定时任务（移动数据/Wi-Fi/屏幕/充电时段）、通知中心（Webhook/SMTP 邮件）页面；性能/省电三档只调整 CPU/GPU 频率上限；UPS 规则与 fnOS 系统设置双向同步；全部面板 POST 操作补齐操作令牌校验；新增 K40 日志轮转与 `upowerd` 日志过滤。
- **系统修复**：统一由原生 `ssh.service` 监听 22 端口，修复与 `k40-ssh.service` 冲突导致的 SSH reset/无 Banner；`k40-smb-auto`/`k40-vol00-perms` 仅处理 USB 路径，不影响 `/vol1`；`k40-fnos-guard` 自动恢复 `www-patch` 与 nginx 注入。
- **隐私清理**：电脑副本中清除 DDNS-GO、fygo-browser、迅雷、相册/回收站、飞牛账号与远程、域名证书、个人 Wi-Fi/DHCP/Samba、旧 SSH 密钥、桌面 Chromium 配置/锁屏密码，以及全部 `k40-battery-audit-*` 临时监测脚本、服务和数据。

完整更新说明、文件校验和限制见 [V2.3.2 发布说明](docs/V2.3.2-RELEASE.md)。

### V2.2.0 新增功能（相对 V2.1.0）

- **K40 统一控制面板**：飞牛桌面入口，覆盖概览 / 网络 / 流量 / 短信 / 外接存储 / 电源与屏幕 / 温控 / 备份，提供移动数据、Wi-Fi、USB OTG、UPS 保护、屏幕开关、短信转发、自动 SMB、流量提醒、温控保护等快捷开关；恢复、重启基带、切换 USB 模式等高风险操作带二次确认。
- **NUT UPS 与电池策略**：`k40-nut-ups` 将 `qcom-battery` 注册为 NUT UPS，`nut-server.service` 可在 fnOS 界面显示电池电量、充放电与供电状态；默认充电区间 70%–80%，支持 USB 直供/±2% 保持、低电量阈值（默认 30%）通知 + 2 分钟自动关机、恢复供电自动取消关机并拉起关键服务。
- **多传感器加权温控**：`k40-thermal` 按权重综合 CPU / GPU / 电池 / 基带 / Wi-Fi / 主板 / 充电 IC 温度，加权阈值 48°C 限频、56°C 强制停任务、66°C 热重启；同时为每个模块设置独立限值，带滞回、冷却和重启冷却，面板可查看与控制。
- **USB Type-C 模式管理**：`k40-usb-mode` 支持网卡模式 / OTG Host 模式状态检测、切换日志、切换前网络检查、无其他上联时阻止切网卡避免失联、失败/超时自动回滚、开机恢复上次正常模式。
- **屏幕与电源控制**：电源键单击硬件熄屏/亮屏、长按关机、亮屏自动熄屏；默认开机亮度 20%，面板支持 1–100% 亮度调节并在右侧快捷显示栏提供入口；支持远程重启移动网络基带。
- **移动网络、流量与短信**：有线与 Wi-Fi 均断开时自动切移动数据；流量统计与套餐阈值提醒（默认 30 GB、80/90/100%）；支持基带已有短信的读取、验证码识别、本地通知、Webhook 转发与清空。短信页明确标注限制：当前缺少 IMS/VoLTE 注册，无法保证接收真实空口短信，该功能已停止继续开发。
- **外接存储与自动 SMB**：`k40-vol00-perms` 统一外接存储权限；`k40-smb-auto` 自动把 `/vol00` 挂载的 USB 盘发布为 SMB 共享并在面板显示状态；面板外接存储页显示盘信息并支持安全弹出。
- **配置备份、恢复与升级守护**：`k40-backup` 定期备份 `/etc`、K40 工具与控制面板、`/var/lib/k40`、网络/模块/Samba 配置到 `/vol1/k40-backup/auto`，自动备份保留 7 份、恢复前快照保留 3 份，面板支持创建/恢复（恢复前自动快照并二次确认）；`k40-fnos-guard` 在 fnOS 升级后校验并修复 K40 单元、nginx drop-in 与面板入口。
- **可靠性**：启用 `/dev/watchdog0` + systemd 看门狗（runtime/reboot 30 秒）；记录干净关机标记、异常重启次数、pstore 与 PMIC 开机原因，面板可见；供电恢复钩子自动拉起关键服务。
- **隐私清理增强**：清除 WiFi/NetworkManager 配置、DDNS-GO / fygo-browser / 迅雷及其用户与 UI、旧 FN Connect 证书/域名、trim 授权、SSH 主机密钥、相册/媒体/PostgreSQL、Samba 个人共享、K40 面板备份记录/短信/流量等运行状态、QNN 实验库与测试文件；保留通用默认策略，首次开机重新生成身份与密钥。

完整更新说明、文件校验和限制见 [V2.3.2 发布说明](docs/V2.3.2-RELEASE.md)；V2.2.0 历史说明见 [V2.2.0 发布说明](docs/V2.2.0-RELEASE.md)。

### 🔥 QNN / Hexagon CDSP AI 加速（V2.1.0 起内置的核心亮点）

V2.1.0 把骁龙 870 的 **Hexagon 698 CDSP** 接入了 fnOS 相册 AI 工作流：由系统设置中的 AI 加速开关控制，由相册 AI 管理器实际调用，失败自动回退 CPU，并能在资源管理器看到真实 NPU 占用。V3.2.0 / V3.1.0 原样保留该链路与组件。

**硬件与底层原理**

- **加速单元**：Hexagon 698 CDSP（V66 架构，含 Hexagon Tensor Accelerator），不是 Adreno GPU，也不是 ARM CPU。
- **QNN 栈**：Qualcomm QNN 2.32.6.250402，使用 **V66 DSP 后端**（`libQnnDsp.so` / `libQnnDspV66Stub.so` / `lib/hexagon-v66/unsigned/libQnnDspV66Skel.so`），不是 V68+ 的 HTP 路径。
- **执行链路**：8-bit 量化 QNN DSP 模型（`.so`）→ ARM 侧 `qnn-net-run` → `libQnnDsp.so` → FastRPC `/dev/fastrpc-cdsp` → CDSP `remoteproc1` → Hexagon 698 推理。
- **异构分工**：ARM 负责图像解码、缩放、NMS、5 点关键点对齐与向量归一化；CDSP 负责模型中计算量最大的量化卷积/矩阵运算。`k40-cdsp.service` 开机拉起 `remoteproc1` 并等待 `/dev/fastrpc-cdsp`。

**工作线路**

1. **设置开关**：系统设置 → AI 加速选择 `Qualcomm Hexagon NPU`，写入 `ai_manager` 数据库 `kv` 表 `setting-hardware-id`。
2. **相册人脸**：`ai_manager` 调用 `/usr/trim/lib/ai_manager/com.trim.face_det/cp311/face_det.bin`；该文件是 QNN 包装脚本，仅在选中 Hexagon NPU、CDSP 为 `running`、`/dev/fastrpc-cdsp` 存在且 QNN 文件齐全时，替换执行 `/opt/qnn/official_face/qnn_face_det_server.py`；否则自动回退原 CPU 程序 `face_det.bin.orig`。
3. **官方协议桥接**：QNN 服务监听 `/run/com.trim.face_det_internal.sock`（0600），实现 `ai_manager` 的 `healthCheck` / `inferFaceDet` 内部 RPC，使用 QNN 化的官方 `libofficial_det.so` + `libofficial_rec.so`，返回 512 维 embedding 与人脸框。
4. **独立人脸 API**：`k40-qnn-face.service` 监听 `:8100`，提供 `/health`、`/detect`、`/faces`、`/embed`，使用 SCRFD-500M（640×640）+ MobileFaceNet `w600k_mbf`（112×112，512 维），输出人脸框、5 点关键点与 L2 归一化特征。
5. **NPU 占用采样**：内核无 `CONFIG_QCOM_STATS`，由 `qcom-stats-provider.service` 提供用户态 `/run/qcom_stats/cdsp`；QNN 任务通过 `cdsp_busy_mark.py` 累加 19.2 MHz busy ticks，provider 换算 sleep/idle ticks 后由资源管理器显示 NPU 百分比，并修复了任务结束后约 1 分钟的假 100% 拖尾。

**能完成的工作与提速场景**

- **已内置模型**：SCRFD-500M 人脸检测、MobileFaceNet 人脸识别（8-bit QNN DSP）；fnOS 官方人脸检测 `det.onnx` / 识别 `rec.onnx` 已转为 8-bit DSP 模型（`libofficial_det.so` / `libofficial_rec.so`），用于相册官方 AI 人脸流水线。
- **典型任务**：相册批量人脸检测、5 点关键点对齐、512 维特征提取、人物聚类/相似人脸识别；新照片增量识别；通过 HTTP API 为脚本或第三方提供人脸检测与特征提取；后续可按同样流程扩展其他 8-bit QNN DSP 模型。
- **提速点**：批量相册扫描、多脸照片识别、重复聚类/重新识别时，把检测和特征提取从 ARM CPU 卸载到 CDSP，降低 CPU 占用，给 PostgreSQL、缩略图和其他系统服务留出算力。K40 实测：SCRFD 检测约 190–270 ms，2 张脸检测+批量识别约 410–450 ms，单张 112×112 特征约 200 ms（含 `qnn-net-run` 启动开销；实际随分辨率、人脸数与负载波动）。
- **精度**：QNN 8-bit 特征与 ONNX Runtime FP32 特征余弦相似度约 0.92–0.96，检测框/置信度基本一致。
- **边界**：`k40-clip.service`（`:8101`）的 MobileCLIP 图片/文本向量服务使用 **ONNX Runtime CPU**，不是 QNN/CDSP 推理；视频转码走 Venus V4L2，也与 QNN 无关。QNN 当前不是任意模型即插即用，新模型仍需离线转换与量化校准。

完整原理、接口、实测与验证见 [V2.1.0 发布说明](docs/V2.1.0-RELEASE.md)。

### 全套修复（V3.2.0 / V3.1.0 / V3.0.0 / V2.3.2 / V2.2.0 / V2.1.0 已全部内置；V1.0.0 通过 BAT 安装）

| 功能 | 说明 |
|---|---|
| 电源键 | 单击切换亮屏/熄屏；长按 ≥ 3 秒关机；亮屏 5 分钟自动熄屏 |
| 设备信息 | 正常显示 CPU/GPU 型号、架构、核心数，以及内存规格/频率 |
| 资源管理 | 修复进程与服务列表空白（`resmon_service` 补丁） |
| UPS 充电 | 系统设置 → 电源和硬件 → UPS 增加充电上下限 |
| 低电量关机 | “直到电量不足”增加百分比输入；低于阈值发通知“电量低于设定值，将于2min后自动关机”，2 分钟后关机 |
| USB 直供 | 达到充电上限后自动开启直供，阈值与充电上限同值，电池几乎不充不放 |
| 右侧状态栏 | 增加电量卡片，显示当前电量、UPS 规则和电源连接情况，并优化各卡片尺寸 |
| 控制台固定标题 | 物理屏幕顶部始终固定显示 fnOS logo、主机名、登录 IP 与 Web UI 地址，系统日志只在下方滚动；同时屏蔽反复启动失败的 `adsprpcd_audiopd.service`，避免 FastRPC `No session available` 每 5 秒刷屏 |
| 应用中心权限修复 | 自动修复 `/vol1/appcenter-downloads/*-tpk` 等安装包目录缺失的可执行权限，解决安装 DDNS-GO 等应用时报 `permission denied` / “执行脚本出错且原因未知” |
| 应用中心共享目录权限 | 同步修复 `/vol1/@appshare` 与 `/vol1/@appshare/fnosBrowser` 权限，解决 Chrome 浏览器（fygo-browser）安装时提示“无法创建浏览器数据或下载目录” |
| 相册权限与所有者守护 | 自动补齐 `/vol1/@appmeta/trim.photos` 的 `postgres` 用户 `--x` ACL；监听 `/vol1/1000/Photos`，将 `root` 属主的上传/备份照片自动改回 `admin:Users`，避免回收站永久删除报 `Does not exist or no permission` |
| FN Connect 修复 | 给 `trim_nginx` 增加 `PrivateTmp=false` drop-in，修复 `Ngx status: 100000101` / `FN Gateway Issue 100000101`；同步校验/生成唯一的 `/etc/device_id` 与 `/usr/trim/etc/machine_id`，避免云端判定重复设备下发 `Got Account Unbind` 及 `401 Access token invalid` |
| 基带 5G 快速自愈 | 将 5G 注册卡死后强制回落 LTE 的阈值由 120 秒缩短为 30 秒，避免基带卡死导致约 2 分钟整机断网和 FN 远程掉线 |
| 四网 APN | 自动配置 Telecom（ctnet）、Unicom（3gnet）、Mobile（cmnet）、Broadnet（广电 46015 / cbnet）四个 NetworkManager profile；`k40-data` / `k40-cell-watch` 按运营商码自动匹配，Web 移动网络页面 APN 下拉同步显示含广电在内的全部四家 |
| zram 压缩 swap | 启用 `/dev/zram0` + zstd 压缩 swap，默认内存 50%、上限 4 GiB、优先级 100，开机自启 |
| Chromium 与证书环境 | 自动安装 Chromium 浏览器；当前 fnOS 固件证书签发后端默认使用 Let's Encrypt 正式环境，无 staging 测试环境开关 |

### 控制台固定标题说明

- 安装 `/usr/local/bin/k40-console-header` 与 `k40-console-header.service`，并给 `getty@tty1` 增加 `10-k40-header.conf`（`TTYReset=no`、`TTYVHangup=no`、`TTYVTDisallocate=no`）。
- 自动为 `getty@tty1` 的 `override.conf` 补上 `agetty -i`，避免登录提示清屏；原文件会备份到 `/var/backups/k40-allinone/<时间戳>/`。
- 标题内容读取 `/etc/issue`，自动解析 logo、OS version、Hostname、IPv4 与 Web UI 端口；修改 IP 后会自动刷新。
- 顶部固定区域约 14 行，下方通过终端滚动区域（DECSTBM）显示系统日志。
- 屏蔽仅用于音频保护域的 `adsprpcd_audiopd.service`（该服务在本机反复启动失败并持续输出 FastRPC `No session available` 日志），不影响 CDSP/QNN。

### 应用中心权限修复说明

- 安装 `/usr/local/bin/k40-appcenter-permfix` 与 `k40-appcenter-permfix.service`（开机自启）。
- 通过 inotify + 周期扫描监控 `/vol1/appcenter-downloads/*-tpk`、`@appcenter/@appdata/@appmeta` 下的 DDNS-GO 目录，以及 `/vol1/@appshare`、`/vol1/@appshare/fnosBrowser`；目录缺少 `x` 位时自动补为 `755`，并为 `server/ddns-go-*` 补可执行位。
- 同步检查 `/vol1/@appmeta/trim.photos` 的 POSIX ACL：缺失 `user:postgres:--x` 时自动补回，避免相册上传/人脸识别等数据库访问失败。
- 监听 `/vol1/1000/Photos`：新上传或手机备份生成的文件若属主为 `root:root`，自动改为 `admin:Users 644`，修复相册回收站永久删除失败。
- 仅在权限不足或相册文件属主异常时修改属性，不修改其他用户数据；适用于应用中心安装 `run-as: package` 类应用（DDNS-GO、fygo-browser 等）失败的情况。
- 查看状态与日志：`systemctl status k40-appcenter-permfix.service`、`journalctl -u k40-appcenter-permfix -n 50`。

### FN Connect 修复说明

- 网关校验：新增 `/etc/systemd/system/trim_nginx.service.d/20-k40-shared-tmp.conf`（`PrivateTmp=false`），使 nginx 与 `network_service` 共享挂载命名空间，`/proc/<nginx>/exe` 恢复为 `/usr/trim/nginx/sbin/nginx`，不再出现 `Ngx status: 100000101`。
- 设备唯一 ID：刷机包内所有设备共用旧 `/etc/device_id`（`be518d480b214e8a8d101bbd85ae1fe1`），且 `trim` 的 `machine_id` 由设备 ID 派生。脚本只在检测到旧默认值或非法值时生成新的 32 位十六进制 ID，并把 `/usr/trim/etc/machine_id` 同步为「新设备 ID + 8 位后缀」；已有唯一 ID 会保留，不会重复轮换。
- 只有在 ID 发生变化时才重启 `accountsrv` 和 `trim_connect`；修改前原文件会备份到 `/var/backups/k40-allinone/<时间戳>/`。首次从旧镜像升级后需退出 FN 账号重新登录一次；重复运行脚本不会改变 ID。
- 验证：`systemctl show -p PrivateTmp --value trim_nginx` 应为 `no`；`cat /etc/device_id` 与 `cat /usr/trim/etc/machine_id` 的前 32 位应一致且不能是旧默认值；日志 `/var/log/trim-connect/pxy.info.log` 中的 run id 应以新的 32 位 ID 开头。

### 基带 5G 掉网快速自愈

- 5G NR 注册被网络拒绝或 5G 小区消失后，移植的 SDX55 基带可能卡在 `state=4, tech=0` 而不自动回落到 LTE，造成整机断网。
- 脚本通过 `/etc/systemd/system/k40-modem-mode.service.d/10-k40-fast-recover.conf` 设置 `K40_MODE_BAD=30`，将强制切 LTE 的等待阈值从 120 秒缩短到 30 秒；若写回 5G 后再次掉网，脚本会本轮锁定 LTE，优先保证网络和 FN 远程可用。

详见 [功能与补丁说明](docs/FEATURES.md)。

---

## 注意事项（摘要）

- 仅支持 **alioth**（Redmi K40 / K40 5G / POCO F3 / Mi 11X）；不要刷到其他机型。
- 分区必须**手动准备**，安装脚本只检查并写入；`fnos_vol` 不会被格式化。
- 默认密码公开写在文档中，**首次登录务必修改**。
- fnOS 大版本升级可能覆盖前端/服务/`getty@tty1` 配置，升级后**重新运行 BAT** 或使用 V3.2.0 / V3.1.0 / V3.0.0 / V2.3.2 内置的 `k40-fnos-guard` 校验修复（可自动恢复 `www-patch` 与 nginx 注入）；V3.2.0 / V3.1.0 / V3.0.0 / V2.3.2 / V2.2.0 / V2.1.0 刷机包已内置全部补丁，无需运行 BAT。
- 应用中心权限修复默认监控 `/vol1` 卷；如果存储池不在 `/vol1`，需自行调整脚本中的路径。
- 手机长期插电当 NAS 时注意散热与电池安全；实测 USB 输入侧整机平均功耗约 2.0–2.4 W（测试环境，非保证值）。
- 使用旧版本 BAT 或手动修过 FN 后，直接运行新版 BAT 不会产生冲突：已有唯一 `device_id`/`machine_id` 会保留，drop-in 文件内容一致时不会重启 nginx/基带服务；所有被覆盖文件都会先备份。
- 5G 信号不稳定时脚本会先尝试恢复 5G，多次失败会锁定 LTE；若 FN 远程是刚需，建议手动固定 LTE（详见 FAQ）。
- 项目为非官方社区作品，与小米、fnOS 官方无关。

完整说明见 [注意事项与限制](docs/LIMITATIONS.md) 和 [FAQ](docs/FAQ.md)。

---

## 仓库结构

```text
.
├── flash-package/              # 刷机包安装脚本与工具脚本（大文件在 Release）
│   ├── 安装飞牛.bat / 安装飞牛.ps1
│   ├── 刷机说明.md
│   ├── payload/checksums.sha256
│   └── tools/arm64/*.sh
├── allinone-bat/               # 全套修复 BAT 源码与构建脚本
│   ├── main_template.bat
│   ├── build_bat.py / verify_bat.py
│   ├── k40-powerkey / k40-ups-policy / server.py
│   ├── k40-console-header / k40-console-header.service / 10-k40-header.conf
│   ├── k40-appcenter-permfix / k40-appcenter-permfix.service
│   ├── k40-zram-init.sh / k40-zram.service     # /dev/zram0 + zstd 压缩 swap
│   ├── k40-apn-setup.sh / k40-data / k40-cell-watch  # 四网 APN（含广电 46015/cbnet）
│   ├── 20-k40-shared-tmp.conf              # nginx PrivateTmp=false（FN Connect 网关修复）
│   ├── k40-fn-identity-fix.py              # device_id / machine_id 唯一化（幂等）
│   ├── 10-k40-fast-recover.conf            # 基带 5G 掉网 30 秒自愈阈值
│   ├── Setting-k40hw.js / index-D1auxRov.js
│   └── k40-allinone-install.sh
├── rootfs-overlay/             # rootfs 首次开机自初始化文件（含唯一设备 ID 服务）
├── tools/                      # boot/initramfs 构建与 rootfs 准备脚本
└── docs/                       # 中英文文档
```

---

## 从源码构建

```bash
cd allinone-bat
python build_bat.py
python verify_bat.py
```

输出位于 `allinone-bat/dist/K40-飞牛全套修复设置.bat`（Release 附件名使用 ASCII：`K40-fnOS-allinone-fixes.bat`）。Boot 镜像与 rootfs 清理/打包方法见 [源码构建](docs/BUILD.md)。

---

## 致谢与声明

- 感谢 fnOS 提供系统基础；感谢社区已有的 SM8250/alioth 主线与内核移植工作。
- `plink.exe` 来自 PuTTY 0.85（其原始许可证适用），仅用于 Windows 下通过 SSH 上传补丁。
- 本项目未包含任何商业授权；刷机、修改系统有变砖、丢基带、数据丢失风险，使用即表示你理解并自行承担风险。