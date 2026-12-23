# 功能与补丁说明

本文说明刷机包底层做了什么，以及 `K40-fnOS-allinone-fixes.bat` 安装的全部功能、文件位置和注意事项。

---

## 一、底层系统与 Linux 驱动支持

### 1. 内核与启动

- 内核：`Linux 7.2.2-alioth #43`，设备树基于 alioth 实际硬件。
- 通用 initramfs（`tools/init_fnos_generic.sh`）：
  - 通过 GPT `PARTLABEL=fnos_root` 查找 fnOS 根分区，找不到时扫描带 fnOS 标记的 ext4 分区；
  - 启动时删除 Android 第二 UFS LUN（`sde`），避免 fnOS 存储管理误挂 Android 分区；
  - 提供 USB NCM/ACM 救援 shell；挂载失败时不会静默重启。
- 内核模块与固件：

| 模块 | 说明 |
|---|---|
| `md-mod.ko` | 兼容 fnOS lockless bitmap 版本字，修复存储池创建/等待 126 秒问题 |
| `venus-core/dec/enc.ko` | Venus V4L2 硬件视频编解码，fnOS 启用 GPU 转码 |
| Adreno 650 / GMU | `a650_gmu.bin`、`a650_sqe.fw` 等 GPU 固件 |
| ath11k / QCA6390 | Wi-Fi 与蓝牙固件/驱动 |
| MHI / ESOC / mhi_wwan / rmtfs | SDX55M 基带启动、远程 EFS、QMI 通道 |
| 音频 / 触控 / 快充 / USB | 日常使用与 USB 网络 |

### 2. fnOS 服务与启动优化

- `k40-assemble-md.service`：按 `PARTLABEL=fnos_vol` 查找并组 md 阵列；空白分区安全跳过。
- `k40-wait-mhi.service/timer` + `k40-wait-mhi.sh`：等待 `mhi1_QMI` 就绪后再启动/重启 ModemManager。
- 移动网络：`k40-modem-mode.service`、`k40-cell-watch.service`、`k40-data-save/restore.service`、`k40-data`、`k40-apn-setup.sh`、`k40-uim-provision.service`、`k40-mobile-web.service`、`ModemManager.service.d` 配置、`mdm-helper-native.service`、`pm-service-native.service`、`mhi-efs-sync.service`、`tqftpserv-sdx55.service`、`rmtfs.service`。
- `k40-assemble-md.sh`、GPU 转码配置、相册写入权限修复、`/etc/fstab` 干净配置、时区设置。

### 3. 首次开机初始化（隐私清理后的补足）

刷机包不携带原机的个人标识/密钥，以下服务在首次开机自动补齐：

| 服务/脚本 | 作用 |
|---|---|
| `k40-rmtfs-seed.service` → `/usr/local/bin/k40-rmtfs-seed.sh` | 若 `/var/lib/rmtfs` 为空，从本机 `/dev/disk/by-partlabel/` 的 `modemst1/modemst2/fsg/fsc/mdm1m9kefs1/2/3` 分区复制到 `/var/lib/rmtfs/{modemst1,modemst2,fsg,fsc,efs1,efs2,efs3}.bin`；已有文件时立即跳过 |
| `k40-ssh-keygen.service` | 首次开机执行 `ssh-keygen -A` 生成新的 SSH 主机密钥 |
| `mhi-efs-sync.service`（原有） | 从实际 MHI EFS 通道同步本机 modem EFS（不再预先打包） |

另外，rootfs 中已删除原机 WiFi 配置、SSH `authorized_keys`、NetworkManager 状态、旧 machine-id、fnOS 授权文件、相册/日志/应用数据、旧备份和个人文件。

---

## 二、全套修复 BAT 的安装流程

`K40-fnOS-allinone-fixes.bat` 是自解压批处理（GBK 编码，适配中文 Windows CMD）：

1. 提示输入 K40 飞牛局域网 IP，校验格式；
2. 提示输入登录用户名，直接回车默认 `admin`；
3. 释放内嵌组件到临时目录（`%TEMP%\K40-fnos-allinone-*`）；
4. 使用 Windows 自带 `ssh-keyscan` + `ssh-keygen` 获取目标 IP 的 SSH 主机密钥指纹；
5. 用 `prompt.ps1` 以不回显方式读取密码到临时文件；
6. 使用 `plink.exe`（PuTTY 0.85）以 `-hostkey` 校验指纹、`-pwfile` 读取密码登录；
7. 上传组件到 `/tmp/k40-allinone-install`；
8. 通过 `sudo -S` 自动提权执行 `k40-allinone-install.sh`；
9. 输出安装日志，清理临时文件与密码文件。

> 脚本不再硬编码任何设备的 SSH 主机密钥；每次连接前动态读取当前主机的 ed25519 指纹，重新刷机生成新主机密钥后仍可使用。

---

## 三、电源键与自动熄屏

文件：`k40-powerkey`（`/usr/local/bin/k40-powerkey`）、`k40-powerkey.service`、`99-k40-powerkey.conf`（`/etc/systemd/logind.conf.d/`）。

| 操作 | 行为 |
|---|---|
| 单击电源键 | 切换亮屏 / 熄屏 |
| 长按电源键 ≥ 3 秒 | 执行系统关机 |
| 亮屏状态持续 5 分钟无操作 | 自动熄屏 |

- 服务由 systemd 管理并开机自启；`systemd-logind` 配置避免与默认电源键逻辑冲突。
- 安装脚本会重载 logind 配置并重启服务，通过 `k40-powerkey status` 输出状态。
- 升级 fnOS 后如果 logind 配置被覆盖，重新运行 BAT 即可恢复。

---

## 四、CPU / GPU / 内存信息显示

### 1. 显示内容

在 fnOS 页面中正常显示：

- CPU 型号、架构、核心数/线程信息；
- GPU 型号、架构、核心数；
- 运行内存容量、类型、频率等规格信息。

### 2. 实现文件

- `Setting-k40hw.js` → `/usr/trim/www/assets/Setting-k40hw.js`；
- `index-D1auxRov.js` → `/usr/trim/www/assets/index-D1auxRov.js`（包含右侧状态栏电量卡片与 UPS 配置接口）；
- nginx 增加 `location ^~ /k40-assets/` 命名空间，前端从 `/k40-assets/...` 加载并禁用缓存，避免旧缓存导致页面不生效；
- `preload-helper-DgFuoWHe.js` 与 `index.html` 做对应路径补丁；
- 后端 `server.py` 提供 `/k40-mobile-api/ups-config` 等接口。

> 不同 fnOS 版本的前端资源哈希可能不同；当前补丁基于 fnOS 1.2.1011 验证。大版本升级后若页面结构变化，需要更新补丁并重新运行 BAT。

---

## 五、资源管理进程/服务列表修复

### 问题原因

K40 内核环境下 `/proc/<pid>/io` 不可用，fnOS 的 `resmon_service` 读取进程 IO 时抛错，导致资源管理里的进程与服务列表空白/报错。

### 修复方式

`k40-allinone-install.sh` 对 `/usr/trim/bin/resmon_service` 的 `ParseProcIOSpeed` 函数入口（偏移 `0x105ae0`）打补丁：

```asm
mov w0, #0
ret
```

即直接返回 0 跳过 IO 读取。脚本会校验原字节，已打补丁则跳过，字节不匹配则中止并保留原文件。

### 已知现象

- 进程列表恢复显示；
- “硬盘读写”列显示 `0` 或 `-` 属于内核限制，不是补丁失效。

---

## 六、UPS 充电上下限、低电量关机与 USB 直供

### 1. 设置位置

fnOS → **系统设置 → 电源和硬件 → UPS**：

- 新增 **充电下限 / 充电上限** 百分比设置；
- 关机等待方式选择“**直到电量不足**”时，增加一个百分比输入框；
- 新增 **USB 直供阈值** 开关与说明；该阈值与充电上限捆绑为同一值，避免冲突。

### 2. 充电上下限

- `chargeMin`：低于该值连接充电器时允许充电；
- `chargeMax`：达到该值后停止充电，避免长期满电；
- 建议保持 `chargeMin < chargeMax`，不要设置成相等，否则没有回差区间，容易在阈值附近频繁切换。
- 配置保存在 `/var/lib/k40/ups-policy.json`，默认值：

```json
{"chargeMin":20,"chargeMax":100,"lowBattPercent":20,"upsEnabled":false,"shutdownPolicyType":"LOWBATT","shutdownPolicyOnBattValue":1,"usbDirectSupply":false}
```

### 3. 低电量通知与自动关机

当启用 UPS 策略且关机策略为 `LOWBATT` 时：

1. 电量低于设定百分比 `lowBattPercent`；
2. 发出系统通知：**“电量低于设定值，将于2min后自动关机”**；
3. 启动 2 分钟倒计时；
4. 2 分钟后执行系统关机（若期间恢复充电或电量回升，按策略取消/不关机，以实际脚本逻辑为准）。

### 4. USB 直供模式

- 当 `usbDirectSupply=true` 且电量达到充电上限（与直供阈值同值）时，进入 USB 直供：
  - 优先由 USB 供电承担整机负载；
  - 电池保持几乎不充不放，避免反复充放电；
- 直供控制基于 charger 的 `FCC=500mA`、动态 `ICL`（约 200mA–3A）与 EMA 平滑，具体以 `/usr/local/bin/k40-ups-policy` 实现为准；
- 修改充电上限会同步调整直供阈值，UI 会避免与充电上下限产生冲突。

### 5. 右侧状态栏

- 新增电池卡片：显示当前电量、当前 UPS 规则、电源连接情况（充电器/电池）；
- 运行状态卡片适当放大，CPU/内存/GPU 三个圆环间距增大；
- 存储读写卡片适当缩小，整体更易读；
- 数据来自 `server.py` 的 `/k40-mobile-api/ups-config` 与原有系统接口。

---

## 七、控制台顶部固定 logo / 登录 IP 与滚动日志

### 1. 解决的问题

K40 作为 NAS 运行时，物理屏幕（tty1）会不断输出内核与 systemd 日志，把最上方的 fnOS logo、登录 IP 和 Web UI 地址刷走，导致需要看屏幕确认 IP 时看不到关键信息。

### 2. 实现方式

- `/usr/local/bin/k40-console-header`：Python 守护脚本，读取 `/etc/issue` 解析 logo、OS version、Hostname、IPv4 与 Web UI 端口，在 tty1 顶部固定绘制标题；
- `/etc/systemd/system/k40-console-header.service`：由 systemd 管理、开机自启，`Before=getty@tty1.service`；
- `/etc/systemd/system/getty@tty1.service.d/10-k40-header.conf`：为 getty 增加 `Wants/After=k40-console-header.service`，并设置 `TTYReset=no`、`TTYVHangup=no`、`TTYVTDisallocate=no`；
- 安装脚本会在现有 `getty@tty1.service.d/override.conf` 的 `agetty` 命令中补充 `-i`（已存在则跳过），防止 getty 启动时清屏；修改前会备份到 `/var/backups/k40-allinone/<时间戳>/`。

### 3. 显示与刷新行为

- 顶部固定区约 14 行，依次为 fnOS logo、OS version、Hostname、所有 IPv4 行、`Web UI: http://<主IP>:<端口>` 以及 `K40 SYSTEM LOG` 分隔线；
- 通过 DECSTBM 设置滚动区域（`top=h+1` 到底部），系统日志只在下方滚动，不会覆盖顶部标题；
- 使用 `/dev/vcsa1` 检测顶部标题是否仍然存在，并每 1.5 秒检查 `/etc/issue`、终端尺寸变化；IP 修改后会重新绘制；
- 重绘时临时降低 `printk` console loglevel，避免绘制过程被内核日志打断，完成后恢复原值；
- 日志颜色：logo 青色、系统信息白色、IP 绿色、Web UI 黄色、分隔线蓝色。

### 4. 验证与注意事项

- 状态：`systemctl status k40-console-header.service`，日志：`journalctl -u k40-console-header -n 50`；
- 该功能依赖 tty1 与 `/dev/vcsa1`，仅影响本机物理屏幕输出，不影响 SSH 和 Web 管理；
- 如果 fnOS 升级覆盖了 getty 配置，重新运行 BAT 即可恢复；若登录提示仍清屏，检查 `override.conf` 中是否包含 `agetty -i` 以及 `10-k40-header.conf` 是否存在。

---

## 八、应用中心安装包目录权限自动修复（DDNS-GO 等）

### 1. 问题现象与原因

在应用中心安装 DDNS-GO 6.18.3 时会反复失败，报错类似：

```text
fork/exec /vol1/appcenter-downloads/DDNS-GO-6.18.3-tpk/cmd/install_init: permission denied
```

错误码 10237，应用界面可能只显示“执行脚本出错且原因未知”。原因是 DDNS-GO 包 `config/privilege` 声明了 `"run-as": "package"`，需要以 `DDNS-GO` 用户执行安装脚本；但应用中心每次解压后，安装包外层目录权限可能变成 `644`（缺少 `x` 位），且父目录 `/vol1/appcenter-downloads` 若为 `750 root:root` 或缺少 other 执行位，`DDNS-GO` 用户无法进入目录执行 `cmd/install_init`。并非所有应用都会触发，取决于包目录权限及是否声明 `run-as: package`。

### 2. 修复方式

- `/usr/local/bin/k40-appcenter-permfix`：Python 守护脚本，通过 ctypes 调用 libc inotify 监听 `/vol1/appcenter-downloads`；
- 监控目标：
  - `/vol1/appcenter-downloads/*-tpk`（覆盖所有应用安装包目录，不再局限于 DDNS-GO）；
  - `/vol1/@appcenter/DDNS-GO`、`/vol1/@appdata/DDNS-GO`、`/vol1/@appmeta/DDNS-GO`；
- 对缺少执行位的目录自动 `chmod | 0o111`（如 `644 → 755`）；对 `server/ddns-go-*` 可执行文件补执行位；确保 `/vol1/appcenter-downloads` 至少具备 other 执行位（`711/751`）；
- 采用事件驱动（inotify 事件唤醒）加 1 秒周期兜底扫描，新建目录/解压文件后可快速修复，空闲时占用 CPU 很低；
- `/etc/systemd/system/k40-appcenter-permfix.service`：开机自启，异常自动重启。

### 3. 验证方法

```bash
systemctl status k40-appcenter-permfix.service
journalctl -u k40-appcenter-permfix -n 50 --no-pager
```

也可以手动把测试目录改成 `644`，约 1 秒内会被恢复为 `755`。修复后重新在应用中心安装 DDNS-GO 即可成功；安装完成后默认监听 `9876` 端口。

### 4. 注意事项

- 该修复只补充目录/可执行文件缺少的权限位，不改变所有者，不修改用户数据；
- 默认路径基于存储池位于 `/vol1`；如果你的存储池挂载在其他路径，需要修改脚本中的 `BASE` 与 `TARGET_GLOBS`；
- 权限修复只适用于“缺少 x 位导致无法进入/执行”的情况；若遇到 SELinux、只读挂载或磁盘满等其他错误，请查看 `journalctl` 和应用中心日志。

---

## 九、安装文件与备份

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
| `/usr/local/share/k40-mobile/server.py` | UPS/UPS 状态 API 服务 |
| `/usr/local/bin/k40-ups-policy` | 充电/UPS/直供策略守护 |
| `/etc/systemd/system/k40-ups-policy.service` | 策略服务 |
| `/var/lib/k40/ups-policy.json` | 当前 UPS 配置 |
| `/usr/local/bin/k40-console-header` | 控制台顶部固定标题守护脚本 |
| `/etc/systemd/system/k40-console-header.service` | 控制台标题服务 |
| `/etc/systemd/system/getty@tty1.service.d/10-k40-header.conf` | getty tty1 附加配置 |
| `/etc/systemd/system/getty@tty1.service.d/override.conf` | getty tty1 原配置（自动补充 `agetty -i`） |
| `/usr/local/bin/k40-appcenter-permfix` | 应用中心权限修复守护脚本 |
| `/etc/systemd/system/k40-appcenter-permfix.service` | 应用中心权限修复服务 |

### 备份与回退

- 每次运行 BAT 会备份被覆盖文件到 `/var/backups/k40-allinone/<时间戳>/`；
- 安装脚本不修改 `/vol1` 中的用户数据；
- 回退单个文件可从对应备份目录复制，或刷回刷机包中的原始 rootfs（会丢失系统内改动）。

---

## 十、功耗参考

在测试设备上（K40，fnOS 待机、关闭屏幕、USB 供电）实测：

- USB 输入侧整机平均功耗约 **2.0–2.4 W**（不同采样窗口约 2.14–2.24 W）；
- 系统侧负载约 2.0 W 级；
- `pm8150b-charger/current_now` 原始读数约为实际输入电流的 1/5，直接使用未校准读数会严重低估功耗；
- 屏幕点亮、WiFi 传输、存储读写、外接 OTG 设备会明显增加功耗，以上仅为参考。