# Redmi K40（alioth）飞牛 fnOS 移植与全套修复

[![English](https://img.shields.io/badge/README-English-blue)](README_EN.md)
![Device](https://img.shields.io/badge/Device-Redmi%20K40%20%2F%20alioth-e1000e)
![SoC](https://img.shields.io/badge/SoC-Snapdragon%20870-ff6900)
![Kernel](https://img.shields.io/badge/Kernel-Linux%207.2.2--alioth-1f6feb)
![fnOS](https://img.shields.io/badge/fnOS-1.2.1011-00a870)
![Status](https://img.shields.io/badge/Status-Experimental-orange)
![License](https://img.shields.io/badge/License-Community%20Project-lightgrey)

将 **飞牛 fnOS** 移植到 **Redmi K40 / K40 5G / POCO F3 / Mi 11X（代号 alioth，骁龙 870）** 的非官方社区项目。目标是把一台闲置手机变成一台可长期插电运行、带 Web 管理、存储池、硬件转码、移动网络、UPS 电池策略和完整电源键控制的迷你 NAS。

本仓库不仅提供可直接刷入的完整刷机包，也提供全部安装脚本、补丁源码、首次开机初始化脚本、隐私清理方案与中英文文档，方便复现、审查和二次开发。

> **当前状态**：社区实验性移植，已验证环境为 fnOS **1.2.1011** + **Linux 7.2.2-alioth #43**。刷机会清空 `fnos_root` 并覆盖目标槽位 `boot`，请先备份并自行承担风险。

---

## 原始登录账号与首次使用（重要）

刷机包是**全新初始化系统**，不会保留原机系统账号、WiFi、SSH 密钥或任何个人数据。首次刷入后使用以下公开默认账号登录：

| 项目 | 默认值 |
|---|---|
| 用户名 | `admin` |
| 登录密码 | `admin1234567891011` |
| SSH 账号 | `admin` / `admin1234567891011`（密码与 Web 相同） |
| Web 管理地址 | `http://<手机IP>:5666` 或 `http://<手机IP>:5667` |
| USB 网络地址 | `usb0` 固定为 `172.16.42.1/24` |
| SSH 端口 | `22` |

**首次登录后请立即完成：**

1. 修改 Web 管理员密码，并同步修改 SSH 密码（两者默认相同）；
2. 在 fnOS 网络设置中连接自己的 WiFi（刷机包不携带原机 WiFi）；
3. 在【存储空间】中使用 `fnos_vol` 创建存储池；
4. 如页面提示 fnOS 激活/登录，按页面指引完成；
5. 不要把修改后的密码、SSH 私钥、EFS/基带备份写进公开仓库或发给他人。

> 默认密码是公开写在文档中的，仅用于首次安装调试。暴露在公网或不可信局域网前必须修改密码，并限制 22 / 5666 / 5667 端口的访问范围。

---

## 项目简介

Redmi K40 搭载骁龙 870（SM8250）、Adreno 650 GPU、QCA6390 Wi-Fi、SDX55M 5G 基带和 UFS 3.1 存储，硬件规格非常适合运行轻量 NAS 系统。本项目将主线 Linux 内核、设备树、驱动/固件和 fnOS rootfs 整合为可在手机上运行的方案，并针对手机形态补齐了一整套桌面系统缺失的能力：

- 通过 GPT 分区标签定位系统盘与存储池，不依赖固定设备号，兼容不同分区布局；
- 提供 Adreno 650/GMU、Venus V4L2 硬件编解码、ath11k Wi-Fi/蓝牙、SDX55M 基带与音频/触控/快充等完整驱动；
- 把 fnOS 的 Web 界面、系统设置、资源管理器和右侧状态栏适配到 K40，并修复 CPU/GPU/内存显示、进程列表、系统设置闪退等问题；
- 针对手机内置电池增加 UPS 充电上下限、低电量提醒与 2 分钟自动关机、USB 直供模式；
- 用一把 Windows BAT 脚本即可完成 SSH 连接、提权、备份和全套补丁安装，重刷或升级后也能快速恢复。

刷机包**不携带任何原机隐私数据**：WiFi 配置、SSH 密钥、IMEI/EFS 备份、machine-id、相册/日志/个人文件均已清理；首次开机时由手机本机的 modem 分区重新生成 rmtfs 数据并生成新的 SSH 主机密钥。

---

## 相关文章与视频

| 类型 | 内容 |
|---|---|
| 酷安文章 | [红米 K40 刷入飞牛 fnOS 分享](https://www.coolapk.com/feed/75729921?s=NmUxMWQ5NDUxMTIyM2RiZzZiMmE2M2Izega1673) |
| 哔哩哔哩视频 | [红米K40刷入原生飞牛FNOS ARM版 非虚拟机，刷机包见视频简介末尾](https://b23.tv/C9zsh3F) |

> 以上为第三方社区分享内容，页面说明和下载方式可能随发布时间变化；刷机包、修复脚本与校验值请以本仓库 Releases 和文档为准。

---

## 适用设备与环境

| 项目 | 要求 / 已验证值 |
|---|---|
| 设备型号 | Redmi K40 / K40 5G / POCO F3 / Mi 11X（代号 **alioth**） |
| 平台 | 骁龙 870（SM8250），Adreno 650 |
| Bootloader | 已解锁，可进入 TWRP Recovery 并使用 ADB |
| fnOS 版本 | **1.2.1011**（其他版本可能需要重新适配前端补丁） |
| 内核 | **Linux 7.2.2-alioth #43** |
| 分区 | `fnos_root`（ext4，最低 12 GiB，建议 ≥ 24 GiB）+ `fnos_vol`（存储池，建议空白/未格式化） |
| 刷机电脑 | Windows 10/11，带 ADB 驱动与系统自带 OpenSSH |
| 安装补丁 | Windows 电脑与 K40 处于同一局域网，能访问 K40 的 22 端口 |

> 仅适用于 **alioth**，请勿刷到其他机型。不同批次机器的屏幕、触摸或射频校准可能存在细微差异。

---

## 发布文件与校验

完整二进制发布在 [Releases v1.0.0](https://github.com/qwer1234-1234/K40-fnOS/releases/tag/v1.0.0)：

| 发布文件 | 大小 | 用途 |
|---|---:|---|
| `K40-fnOS-flashpkg.zip.001` | 1,992,294,400 B（约 1.86 GiB） | 完整刷机包分卷 1 |
| `K40-fnOS-flashpkg.zip.002` | 297,089,712 B（约 283 MiB） | 完整刷机包分卷 2 |
| `K40-fnOS-allinone-fixes.bat` | 7,234,624 B（约 6.9 MiB） | Windows 一键修复设置脚本 |
| `SHA256SUMS.txt` | 发布文件校验清单 | 校验下载完整性 |

**合并拆分包（Windows CMD）：**

```bat
copy /b K40-fnOS-flashpkg.zip.001 + K40-fnOS-flashpkg.zip.002 K40-fnOS-flashpkg.zip
```

合并后的完整 ZIP 约 2,289,384,112 B（2.13 GiB），内部包含 `安装飞牛.bat`、`安装飞牛.ps1`、`payload/fnos-rootfs.tar.gz`、`payload/boot-fnos-generic.img`、`payload/checksums.sha256` 以及 `tools/` 下的 adb、busybox 和分区/恢复脚本。**不要直接解压 `.001`。**

SHA256 校验值详见 [docs/CHECKSUMS.md](docs/CHECKSUMS.md)，下载后也可用 `certutil -hashfile <文件> SHA256` 自行核对。

---

## 刷机前准备

### 1. 准备分区（必须手动完成）

本刷机包是**方案 1**：只写入 `fnos_root` 和 `boot_a`/`boot_b`，**不自动分区、不扩容、不格式化 `fnos_vol`**。请先解锁 Bootloader，在 TWRP 或分区工具中准备：

| GPT 分区名（PARTLABEL） | 大小 | 文件系统 | 用途 |
|---|---:|---|---|
| `fnos_root` | 最低 12 GiB，建议 ≥ 24 GiB | **ext4** | 飞牛系统盘（安装时会被清空） |
| `fnos_vol` | 按需，例如 ≥ 16 GiB | 建议空白/未格式化 | 进入飞牛后用于创建存储池 |

分区名必须严格匹配 `PARTLABEL`；`fnos_root` 必须已经是 ext4，安装脚本不会替你格式化。请提前备份重要数据，并确保同一时间只连接一台手机。

### 2. 刷机前检查清单

- [ ] 已备份手机中所有需要保留的数据（刷机不会备份 `fnos_root` 旧内容）；
- [ ] 已准备 `fnos_root`（ext4，≥ 12 GiB）与 `fnos_vol` 分区；
- [ ] 已确认电脑安装了 ADB 驱动、能识别 TWRP 下的手机；
- [ ] 已确认刷机包 `.001` 与 `.002` 合并后能正常解压且校验通过；
- [ ] 手机电量充足（建议 ≥ 50%），USB 线连接稳定；
- [ ] 已退出小米账号/查找手机等可能影响解锁或启动的功能；
- [ ] 明确知道目标槽位（A/B），且另一槽位可保留作为 Android 回退入口。

---

## 快速开始

### 1. 刷入 fnOS

1. 手机关机后进入 **TWRP Recovery**，用 USB 连接 Windows 电脑，确认 `adb devices` 能识别。
2. 解压合并后的 `K40-fnOS-flashpkg.zip`，双击 `安装飞牛.bat`。
3. 按提示确认前提条件。脚本会自动校验 payload SHA256、检查 ADB 设备、确认机型为 `alioth`、检查 `fnos_root` 为 ext4 且容量 ≥ 12 GiB。
4. 选择刷入槽位 **A** 或 **B**，再次输入相同槽位确认。
5. 输入大写 **`YES`** 确认写入。
6. 脚本会先把目标槽位原 boot 备份到 `backup\<时间戳>\boot_A.before.img` 或 `boot_B.before.img`，并保存分区信息；随后流式写入约 2.1 GiB 的 `fnos-rootfs.tar.gz`，成功后写入 `boot-fnos-generic.img`。
7. 写入完成后重启手机。**传输 rootfs 过程中不要拔 USB 线。**

### 2. 启动与初始化

- **A 槽**：正常开机通常进入 fnOS；若仍进入 Android，请检查当前活动槽。
- **B 槽**：K40 正常开机可能不加载 B 槽；请关机后长按 **音量上 + 电源键** 走 Recovery 路径启动。若普通开机停在 fastboot，也使用该组合键。
- 首次启动约 30 秒到数分钟，系统会自动生成 SSH 主机密钥、从本机 modem 分区初始化 rmtfs、重建 machine-id 与服务状态。
- 浏览器访问 `http://<手机IP>:5666`，使用 `admin` / `admin1234567891011` 登录，立即修改密码，并连接自己的 Wi-Fi。
- 在 fnOS【存储空间】中选择 `fnos_vol` 创建存储池；之后 `k40-assemble-md.service` 会按 `PARTLABEL=fnos_vol` 自动组 md 阵列。

### 3. 安装全套修复补丁

在 Windows 电脑运行 `K40-fnOS-allinone-fixes.bat`：

1. 输入 K40 飞牛的局域网 IP（例如 `192.168.0.39`）；
2. 输入登录用户名，直接回车默认 `admin`；
3. 按提示输入登录密码（不回显）；
4. 脚本自动获取 SSH 主机密钥指纹、通过 `plink.exe` 登录、上传组件并用 `sudo -S` 提权安装；
5. 安装完成后会重启相关服务并输出状态日志。

安装内容概览：

- 电源键：单击亮屏/熄屏、长按 ≥ 3 秒关机、亮屏 5 分钟自动熄屏；
- CPU/GPU 型号、架构、核心数与内存容量/类型/频率显示；
- 资源管理进程与服务列表修复；
- UPS 充电上下限、低电量百分比提醒与 2 分钟自动关机；
- USB 直供模式（阈值与充电上限同值）；
- 右侧状态栏电量/UPS 规则/供电状态卡片与卡片尺寸优化。

> 如果之前运行过旧版 BAT，新版会先备份再覆盖安装，没有负面叠加影响；已打补丁的 `resmon_service` 会检测并跳过。

详细步骤见 [刷机说明](docs/FLASHING.md) 和 [功能与补丁说明](docs/FEATURES.md)。

---

## 功能详解

### 一、刷机包底层支持

| 模块 | 说明 |
|---|---|
| 内核与启动 | Linux 7.2.2-alioth #43；通用 initramfs 按 GPT `PARTLABEL=fnos_root` 查找根分区，隐藏 Android 第二 UFS LUN，保留 USB NCM/ACM 救援 shell |
| GPU / 视频 | Adreno 650/GMU 固件；Venus V4L2 硬件编解码（`venus-core/dec/enc`） |
| 无线 | ath11k/QCA6390 Wi-Fi 与蓝牙固件/驱动 |
| 移动网络 | SDX55M 基带固件；MHI/ESOC/rmtfs/mhi_wwan；ModemManager 适配；5G→4G 自愈脚本 |
| 存储 | fnOS lockless md bitmap 兼容补丁（`md-mod.ko`），解决创建/等待存储池 126 秒问题；`k40-assemble-md.service` 自动组阵列 |
| 其他硬件 | 音频/功放、屏幕/触控、电池/快充、USB 网络、SSH、USB OTG、相册写入权限修复 |
| 隐私清理 | 移除原机 WiFi 配置、SSH authorized_keys/主机密钥、IMEI/EFS/基带校准、旧 machine-id、相册数据库、日志缓存、旧备份和个人文件 |
| 首次开机补齐 | `k40-rmtfs-seed.service` 从**本机** `modemst1/modemst2/fsg/fsc/mdm1m9kefs1/2/3` 分区初始化 `/var/lib/rmtfs`；`k40-ssh-keygen.service` 生成新 SSH 主机密钥 |

### 二、电源键逻辑

文件：`/usr/local/bin/k40-powerkey`、`k40-powerkey.service`、`/etc/systemd/logind.conf.d/99-k40-powerkey.conf`。

| 操作 | 行为 |
|---|---|
| 单击电源键（≥ 30 ms） | 切换亮屏 / 熄屏 |
| 长按电源键 ≥ 3 秒 | 执行系统关机 |
| 亮屏持续 5 分钟无操作 | 自动熄屏（默认 `K40_SCREEN_TIMEOUT=300`） |

服务由 systemd 管理并开机自启；安装脚本会重载 logind 配置并避免与默认电源键逻辑冲突。升级 fnOS 后若 logind 配置被覆盖，重新运行 BAT 即可恢复。

### 三、CPU / GPU / 内存信息显示

- 显示 CPU 型号、架构、核心数/线程信息；
- 显示 GPU 型号、架构与核心数；
- 显示运行内存容量、类型、频率等规格信息；
- 前端文件：`Setting-k40hw.js` → `/usr/trim/www/assets/Setting-k40hw.js`；
- 通过 nginx `location ^~ /k40-assets/` 命名空间加载并禁用缓存，避免旧缓存导致页面不生效；同步修补 `index-D1auxRov.js`、`preload-helper-DgFuoWHe.js` 与 `index.html`。
- 兼容性基于 fnOS 1.2.1011；大版本升级后前端资源哈希可能变化，需要更新补丁并重新运行 BAT。

### 四、资源管理进程/服务列表修复

K40 内核下 `/proc/<pid>/io` 不可用，fnOS 的 `resmon_service` 读取进程 IO 时抛错，导致资源管理里的进程与服务列表空白。补丁将 `/usr/trim/bin/resmon_service` 的 `ParseProcIOSpeed` 入口（偏移 `0x105ae0`）改为直接返回 0：

```asm
mov w0, #0
ret
```

脚本会校验原字节：已打补丁则跳过，字节不匹配则中止并保留原文件。修复后进程与服务列表恢复显示；“硬盘读写”列显示 `0` 或 `-` 属内核限制，不是补丁失效。

### 五、UPS 充电上下限与低电量保护

设置位置：fnOS → **系统设置 → 电源和硬件 → UPS**。配置保存在 `/var/lib/k40/ups-policy.json`，默认值：

```json
{
  "chargeMin": 20,
  "chargeMax": 100,
  "lowBattPercent": 20,
  "upsEnabled": false,
  "shutdownPolicyType": "LOWBATT",
  "shutdownPolicyOnBattValue": 1,
  "usbDirectSupply": false
}
```

**充电上下限：**

- 充电器在线且电量 ≥ `chargeMax`：停止充电（把 `constant_charge_current_max` 写 0，或进入 USB 直供）；
- 停止充电后电量 ≤ `chargeMin`：恢复充电电流；
- `chargeMax=100` 且未开启 USB 直供：视为不限制充电，不做停充；
- 脚本会持续监测并纠正驱动在插拔充电器后自行恢复的充电电流；
- 建议保持 `chargeMin < chargeMax`，不要设成相同值；相同值没有回差，电量在阈值附近会频繁切换。`79% / 80%` 可以使用，但切换会更频繁。

**低电量通知与自动关机：**

当 `upsEnabled=true` 且 `shutdownPolicyType=LOWBATT` 时：

1. 电量低于 `lowBattPercent` 且当前未充电；
2. 发出系统通知：**“电量低于设定值，将于2min后自动关机”**；
3. 启动 120 秒倒计时；
4. 倒计时期间若恢复供电或电量回升，发送“已恢复供电，已取消自动关机”并取消关机；
5. 倒计时结束仍满足条件则执行 `systemctl poweroff`，失败时回退 `/sbin/shutdown -h now`。

**USB 直供模式：**

- `usbDirectSupply=true` 时，充电上限同时作为直供阈值；
- 插着充电器且电量达到 `chargeMax` 后进入直供：将充电电流限制为 500 mA，并动态调节输入电流上限 ICL（200 mA–3 A，50 mA 步进，EMA 平滑），使电池电流接近 0，整机尽量由 USB 输入供电；
- 电池电流超过 ±30 mA 死区时按比例调整 ICL，避免电池反复充放；
- 拔掉充电器、关闭直供开关、充电上限变化或电量回落到 `≤ chargeMin` 时退出直供并恢复原充电参数；
- 这是软件估算控制，电池仍可能因负载波动有少量充放电，不等同于硬件级旁路供电；
- 修改充电上限会同步修改直供阈值，UI 会避免与充电上下限冲突。

### 六、右侧状态栏

- 新增电池卡片：显示当前电量、当前 UPS 规则和电源连接情况（充电器/电池）；
- 运行状态卡片适当放大，CPU/内存/GPU 三个圆环间距增大；
- 存储读写卡片适当缩小；
- 数据来自 `server.py` 的 `/k40-mobile-api/ups-config` 与系统接口。

---

## 使用注意事项

### 首次开机与账号

- **先改密码再联网使用**：默认密码 `admin1234567891011` 已公开，必须立即修改；如只需本地使用，也不要将 5666/5667/22 端口映射到公网。
- **不要共用默认密码**：如果多人使用同一局域网，建议给不同用户单独建账号，并关闭不需要的 SSH 登录。
- **首次启动较慢**：生成 SSH 密钥、初始化 modem 数据、重建服务状态需要时间，通常 30 秒到数分钟；不要频繁断电。
- **原机 WiFi 不会带入**：进入 fnOS 后自行连接 WiFi；如果 WiFi 不可用，可通过 USB 网卡 `172.16.42.1` 直连电脑救急。
- **激活提示**：移除旧授权并重置 machine-id 后，首次启动可能提示激活/登录，按页面指引完成即可。

### 日常使用

- **长期插电做 NAS**：建议在 UPS 中设置充电上限（如 60%–80%）并开启 USB 直供，降低长期满电与反复充放对电池的影响；仍要注意散热和电池鼓包风险。
- **散热与负载**：手机没有主动散热，GPU 转码、大量读写、高速下载会明显升温并降频；建议放在通风处，避免被褥、枕头等覆盖。
- **存储池**：`fnos_vol` 不会被安装脚本格式化。首次创建存储池会清空该分区数据，操作前确认选对分区。
- **USB OTG**：可接键盘、鼠标、U 盘等；移动硬盘等高功耗设备建议使用带外接供电的 Hub。边充电边 OTG 可能受 USB 角色和供电能力限制。
- **移动网络**：MHI 枚举需要 20–90 秒；5G 在部分地区注册失败会自动回退 LTE。APN 默认 `cmnet`/`ctnet`/`3gnet`，特殊卡需手动设置。
- **系统升级**：在 fnOS 内点击系统升级可能覆盖前端资源、nginx 配置和底层服务，导致 CPU/GPU 显示、状态栏、UPS、进程修复等失效。升级前备份，升级后重新运行 BAT；若新版前端哈希变化，补丁可能需要适配，严重时重刷 rootfs。
- **断电与重启**：不要直接拔电模拟关机；优先使用系统内关机、电源键长按 3 秒或 `poweroff`。低电量自动关机倒计时期间插回充电器会取消关机。
- **备份**：重要数据不要只放在手机单盘上；定期备份到电脑/其他 NAS。刷机与修改系统分区均有数据丢失风险。

### 安全与隐私

- 刷机包已清理原机 WiFi 密码、SSH 密钥、IMEI/EFS/基带校准、相册数据库、日志、旧备份等个人数据；首次开机使用**本机** modem 分区重新生成 rmtfs。
- 不要公开分享自己的 `modemst`/EFS/基带备份、IMEI、WiFi 密码、SSH 私钥、`/var/lib/rmtfs` 或 `/var/backups`。
- 默认 USB 共享网卡 `usb0` 为 `172.16.42.1/24`，在公共网络使用时注意修改默认密码与 SSH 暴露范围。
- 修改过的系统补丁会随 fnOS 升级被覆盖，重新运行 BAT 后请再次确认密码与 SSH 配置未被重置。

---

## 安装、备份与回退

### 目标机主要文件

| 路径 | 说明 |
|---|---|
| `/usr/local/bin/k40-powerkey` | 电源键守护程序 |
| `/etc/systemd/system/k40-powerkey.service` | 电源键服务 |
| `/etc/systemd/logind.conf.d/99-k40-powerkey.conf` | logind 电源键配置 |
| `/usr/trim/www/assets/Setting-k40hw.js` | CPU/GPU/内存显示补丁 |
| `/usr/trim/www/assets/index-D1auxRov.js` | 前端与电量状态栏补丁 |
| `/usr/trim/www/assets/preload-helper-DgFuoWHe.js` | 预加载路径补丁 |
| `/usr/trim/bin/resmon_service` | 已打进程列表修复补丁 |
| `/usr/local/share/k40-mobile/server.py` | UPS 状态 API 服务 |
| `/usr/local/bin/k40-ups-policy` | 充电/UPS/直供策略守护 |
| `/etc/systemd/system/k40-ups-policy.service` | 策略服务 |
| `/var/lib/k40/ups-policy.json` | 当前 UPS 配置 |

### 备份

每次运行 BAT 会先把将被覆盖的文件备份到 `/var/backups/k40-allinone/<时间戳>/`，不会修改 `/vol1` 中的用户数据。

### 回退

- 从备份目录按原路径复制回文件，重启对应服务或整机；
- 或重新刷入刷机包 rootfs（会清空系统分区其他改动，但不会动 `fnos_vol`）；
- 刷机后启动异常时，可在 TWRP 里把 `backup\<时间戳>\boot_X.before.img` 写回对应 boot 分区。

### 切回 Android

若只刷了 B 槽、A 槽仍保留 Android，可重启到 fastboot 后执行：

```bash
fastboot --set-active=a
fastboot reboot
```

也可以关机后按住 **音量下 + 电源** 进入 fastboot，或在 fnOS 内以 root 执行 `reboot bootloader`。不要同时覆盖两个槽位的 boot，以免失去 Android 回退入口。

---

## 常见问题速查

| 问题 | 处理方法 |
|---|---|
| 刷完是新系统还是原账号？ | 新初始化系统；使用默认 `admin / admin1234567891011`，首次登录后立即修改 |
| 刷机包为什么拆成两个文件？ | 完整 ZIP 超过 GitHub 单附件 2 GiB 限制；用 `copy /b` 合并后再解压 |
| B 槽普通开机停在 fastboot？ | 关机后长按 **音量上 + 电源键** 走 Recovery 路径启动 |
| 打开系统设置报错/闪退？ | 运行最新 BAT，完成后 Ctrl+F5 强刷；仍报错查看 nginx/浏览器日志 |
| fnOS 系统升级后会怎样？ | 可能覆盖前端、nginx 和底层服务；升级后重新运行 BAT，严重时重刷 rootfs |
| 一直显示正在搜索/注册网络？ | 等待 20–90 秒；1–3 分钟 5G→4G 自愈；检查 SIM/APN，必要时重启 `k40-modem-mode.service` |
| USB 还能接 OTG 设备吗？ | 可以，键盘/鼠标/U 盘可用；高功耗设备建议带外供电 Hub |
| 进程列表有了但“硬盘读写”为 0？ | K40 内核限制，属正常现象 |
| 充电上下限 79% / 80% 可以吗？ | 可以，但回差小、切换更频繁；长期插电推荐 60%–80% |
| USB 直供真的零电流吗？ | 几乎不充不放，但不是物理零电流；负载突变时仍有少量充放电 |
| 低电量通知/关机没触发？ | 检查 UPS 总开关、`LOWBATT` 模式、百分比和通知服务，查看 `journalctl -u k40-ups-policy` |
| CPU/GPU/内存显示不正确？ | 确认 BAT 成功、Ctrl+F5 清缓存，检查 `/usr/trim/www/assets/Setting-k40hw.js` |
| 功耗大概多少？ | 待机熄屏 USB 供电约 2.0–2.4 W（测试值，非保证值） |
| 如何卸载补丁？ | 从 `/var/backups/k40-allinone/<时间戳>/` 恢复文件，或重刷 rootfs |

更多问题见 [FAQ](docs/FAQ.md)。

---

## 注意事项与已知限制

- 仅支持 **alioth**；分区必须手动准备，`fnos_vol` 不会被格式化。
- 默认密码公开在文档中，**首次登录务必修改**；不要公开分享自己的 EFS/基带备份、IMEI、WiFi 密码或 SSH 私钥。
- fnOS 大版本升级可能覆盖前端资源、nginx 配置和底层服务，升级后重新运行 BAT；若前端哈希/结构变化，需要等待适配。
- 移动网络 MHI 枚举需 20–90 秒；5G 在部分地区可能注册失败并自动回退 LTE；特殊 APN/物联网卡需手动调整。
- UPS 策略依赖 K40 内核 power_supply sysfs 接口；直供为软件估算控制；低电量关机依赖系统通知服务（通知失败仍会关机）。
- 长期插电当 NAS 时注意散热、充电上限与电池安全；手机无主动散热，高负载会降频。
- 实测待机熄屏 USB 供电整机功耗约 **2.0–2.4 W**（约 2.14–2.24 W）；`pm8150b-charger/current_now` 原始读数约为实际输入电流的 1/5，直接使用会严重低估。
- 相机、红外、NFC、指纹、传感器等手机外设未作为 NAS 核心功能验证，不保证可用。
- 本项目为非官方社区作品，与小米、fnOS 官方无关；刷机、修改系统分区可能导致变砖、丢数据或基带异常。

完整说明见 [注意事项与限制](docs/LIMITATIONS.md)。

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
│   ├── Setting-k40hw.js / index-D1auxRov.js
│   ├── k40-allinone-install.sh
│   └── plink.exe
├── rootfs-overlay/             # rootfs 首次开机自初始化文件
│   └── usr/local/bin/ + etc/systemd/system/
├── tools/                      # boot/initramfs 构建与 rootfs 准备脚本
│   ├── build_boot_generic.sh
│   ├── extract_boot.sh
│   ├── init_fnos_generic.sh
│   └── stage1_rootfs.sh
└── docs/                       # 中英文文档
    ├── FLASHING.md / FLASHING_EN.md
    ├── FEATURES.md / FEATURES_EN.md
    ├── LIMITATIONS.md / LIMITATIONS_EN.md
    ├── FAQ.md / FAQ_EN.md
    ├── BUILD.md / BUILD_EN.md
    └── CHECKSUMS.md
```

---

## 从源码构建

### 重建一键修复 BAT

```bash
cd allinone-bat
python build_bat.py
python verify_bat.py
```

输出位于 `allinone-bat/dist/K40-fnOS-allinone-fixes.bat`。`verify_bat.py` 会检查内嵌组件是否完整，构建前请确认 `plink.exe` 与各脚本存在。

### 构建 boot 镜像与 rootfs

```bash
bash tools/build_boot_generic.sh
bash tools/stage1_rootfs.sh
```

完整步骤、依赖与隐私清理清单见 [源码构建](docs/BUILD.md)。

---

## 文档导航

| 文档 | 内容 |
|---|---|
| [刷机说明](docs/FLASHING.md) / [English](docs/FLASHING_EN.md) | 分区准备、TWRP 刷机步骤、A/B 槽启动、回退 |
| [功能与补丁说明](docs/FEATURES.md) / [English](docs/FEATURES_EN.md) | 电源键、CPU/GPU/内存显示、进程修复、UPS 充电与直供、右侧状态栏 |
| [注意事项与限制](docs/LIMITATIONS.md) / [English](docs/LIMITATIONS_EN.md) | 已知限制、兼容性、隐私、功耗、升级注意事项 |
| [常见问题 FAQ](docs/FAQ.md) / [English](docs/FAQ_EN.md) | 无法开机、移动网络、切回 Android、升级失效、报错处理 |
| [源码构建](docs/BUILD.md) / [English](docs/BUILD_EN.md) | BAT 构建、boot 镜像构建、rootfs 隐私清理与打包 |
| [校验值](docs/CHECKSUMS.md) | Release 文件 SHA256 |

---

## 致谢与声明

- 感谢 fnOS 提供系统基础；感谢社区已有的 SM8250/alioth 主线与内核移植工作。
- `plink.exe` 来自 PuTTY 0.85（其原始许可证适用），仅用于 Windows 下通过 SSH 上传补丁。
- 本项目未包含任何商业授权；刷机、修改系统有变砖、丢基带、数据丢失风险，使用即表示你理解并自行承担风险。