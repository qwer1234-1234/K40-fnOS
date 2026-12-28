# Redmi K40（alioth）飞牛 fnOS V3.0.0 完整刷机包说明

> 适用机型：Redmi K40 / K40 5G / POCO F3 / Mi 11X（代号 **alioth**，骁龙 870）  
> 版本：**V3.0.0**（基于 2026-12-28 当前 K40 实机 fnOS 重新只读提取，在电脑副本清理个人数据后制作；内置到 #48 内核的全部最新修复与桌面/系统更新，**刷机后无需再运行 BAT**）  
> 内核：**Linux 7.2.2-alioth #48**（通用启动镜像 + rootfs 模块同步更新）  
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
3. `fnos_vol` 不会被安装包格式化或写入；已有数据会保留（本次刷机包不包含任何人的 `/vol1` 个人文件）。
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
7. 脚本通过 USB 流式传输约 2.8 GB 的 `payload\fnos-rootfs.tar.gz` 到 `fnos_root`，成功后把 `payload\boot-fnos-generic.img`（#48 内核）写入目标槽位 `boot_a` 或 `boot_b`。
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
  - 启用 zram、电源键/UPS、状态栏、控制台固定标题、四网 APN、应用中心权限守护、GPU 负载监控、QNN/AI 加速、K40 桌面等服务。
- 进入飞牛 Web 后，在【存储空间】中选择 `fnos_vol` 对应磁盘/分区创建存储池。存储池创建后，`k40-assemble-md.service` 会按 `PARTLABEL=fnos_vol` 自动组 md 阵列。

---

## 四、V3.0.0 主要更新与新增功能（相对 V2.3.2）

> 详细逐项说明另见包内 `V3.0.0-更新说明.md`；V2.3.2 已有的修复、组件与使用方式全部沿用。

### 1. 内核与底层修复

1. **内核 #46：PM8150B 充电驱动新增再使能节点**：`qcom-pm8150b-charger` 新增 `device/recharge` sysfs 节点，写入 `1` 时执行 `CHARGING_ENABLE_CMD` 0→300ms→1 并重新写入 FCC；读取返回 1/-1/0。驱动 15 秒自动看护在 FCC≤500mA 时关闭，避免与 USB 直供限流策略冲突。
2. **内核 #46：UPS 充电滞回与再使能策略**：`k40-ups-policy` 新增 45 秒调整驻留、单步 50mA、±30mA 死区、80% 目标 -20mA / 79% +90mA / ≤78% +120mA 的阶梯控制；在线且处于 Not charging/Full 持续 45 秒并满足容量≤上限-1 或平滑电流<-10mA 时触发 `recharge`（冷却 90 秒，先抬 FCC≥150mA 再写 recharge 并 30 秒验证），并记录对应状态字段，解决充电终止后无法再充及 50↔150/200mA 抖动。
3. **内核 #47：日志与性能统计修复**：QRTR `failed while handling packet` 由 `pr_err` 降为 `pr_debug`；开启 `CONFIG_TASKSTATS`、`CONFIG_TASK_XACCT`、`CONFIG_TASK_IO_ACCOUNTING`，补齐 `/proc/<pid>/io`；开启 `CONFIG_INTERCONNECT_QCOM_OSM_L3`，`qcom-cpufreq-hw` 在非 `-EPROBE_DEFER` 的 icc 路径失败时告警并继续，修复 `Failed to find icc paths` 导致 cpufreq 丢失。
4. **内核 #47：扩展 USB 网卡支持**：新增 `cdc_mbim.ko`、`huawei_cdc_ncm.ko` 及依赖模块 `cdc_wdm`、`cdc_ncm`、`cdc_ether`、`usbnet`、`mii`（ASIX AX88279 暂无驱动，未包含）。
5. **内核 #48：FT8756 触摸驱动修复（Issue #4 #1）**：保留原装屏默认 `0xA0` + CRC 校验，CRC 失败时本次自动回退 `0x80` 无 CRC 读取，连续 3 次失败后切换无 CRC 模式；`point[60]==0` 或旧协议 `0xEF/0xFF` 按无触摸处理；跳过 `p==0` 槽位，不再伪造 `(0,0)` 触摸；每次成功读取均执行 `input_mt_sync_frame()+input_sync()` 释放抬手槽位；修复 `devm_kzalloc` 内存泄漏、读缓冲区长度不足与 `IRQF_ONESHOT` 线程中断里多余的 `disable_irq/enable_irq`。

### 2. 桌面渲染、显示与触控

6. **桌面切换 GPU 硬件渲染（Issue #4 #4/#5）**：Weston 10.0.1 由 pixman 软渲染 + DRM shadow framebuffer 切换为 Mesa 25.0.7 / freedreno（Adreno 650，`GL renderer: FD650`）GLES 合成；Chromium 启用 ANGLE GL、GPU rasterization、zero-copy，限定 freedreno Vulkan ICD 并禁用 Vulkan，同时绕过 fnOS 内置飞腾 `ftg340` 厂商库，避免 EGL/Vulkan 加载错误。连续拖动卡顿、发热明显和软渲染下 weston 长时运行稳定性风险明显改善。
7. **触控响应与优先级优化**：Weston `repaint-window` 由默认 7ms 调至 1ms，`k40-desktop.service` 增加 `Nice=-10`，GPU 渲染下触摸拖动更跟手，快速连点基本不再丢失。
8. **屏幕刷新率设置**：桌面设置新增“屏幕刷新率”，可选 **120 Hz / 90 Hz**；切换时写入 weston.ini 的 `[output] mode=1080x2400@120` 或 `@90`，自动重启桌面显示服务生效，并显示当前运行刷新率。
9. **状态栏与锁屏挖孔避让**：桌面顶部状态栏与锁屏顶部统一到 **52px 垂直中心线**，锁屏顶部字号统一为 30px、电池样式与桌面一致；时间、星期、灵动岛和右侧状态胶囊保持同一水平线，避免被物理摄像头挖孔遮挡。
10. **GPU 占用显示修复**：新增 `k40-gpu-load.service`、`/usr/local/bin/k40-gpu-load.py`、`/usr/local/lib/k40-gpu-preload.so` 及 `resmon_service.service.d/10-k40-gpu.conf`。采样服务每秒统计 `/proc/<pid>/fdinfo` 中 `drm-engine-gpu` 的客户端增量并写入 `/run/k40-gpu/load`，通过预加载库注入 fnOS 资源监控，供 Web 面板、K40 面板与桌面悬浮钮读取；解决 mainline 内核无 GPU load sysfs 导致 Web 端 GPU 占用一直显示 0。

### 3. 桌面功能、应用与交互

11. **锁屏与自动熄屏修复（Issue #4 #2/#3）**：锁屏期间也执行自动熄屏计时，锁屏/亮屏时重置 idle；无密码锁屏单指上滑距离超过 90px 即解锁并统一清理滑动状态，不再完全依赖可能丢失的 `pointerup`；九宫图案与 6 位数字密码认证流程保持不变。
12. **桌面悬浮钮增强**：新增 **GPU 占用、GPU 温度、实时网速** 悬浮钮；所有悬浮钮固定占用宽度，数值变化不再引起换行跳动；显示中的悬浮钮可通过 ↑ / ↓ 调整先后顺序并自动保存，支持恢复默认；上移/下移按钮放大至 **66×60px**，按钮间距调整为 **50px** 降低误触。
13. **首页应用、应用抽屉与主屏管理**：主屏默认扩展为 16 宫格应用（新增浏览器、下载、传输任务、截屏录屏、便签、时钟、全部应用等）；新增“全部应用”抽屉与全局搜索（支持搜索应用、便签、计算式）；桌面设置新增“主屏应用”开关，可增删主屏图标、查看应用计数并一键“恢复默认排列”。
14. **图标长按拖动排序与锁定**：主屏图标长按约 0.4 秒进入拖动排序，带 FLIP 让位动画与落位回弹，松手自动保存；长按 Dock 图标同样可调整底部快捷栏顺序；桌面设置新增“应用图标锁定”开关，锁定后长按不移动并提示，轻点仍可正常打开应用。
15. **Dock 与系统概览重排**：底部 Dock 去除与主屏重复的“飞牛 fnOS / 终端 / 控制中心 / 相册”，最终精简重排为 5 项：**控制中心、锁定屏幕、电源、系统状态、桌面设置**；移除右下角“快捷操作”卡片，原“系统概览”改为占满整行的全宽卡片，按 4 列 × 2 行显示 8 项信息：CPU 温度、内存占用、存储空间1、已运行时长、电池电量与充电状态、GPU 状态与温度、系统负载、本机 IP。
16. **Dock 新增电源按钮**：在“锁定屏幕”与“系统状态”之间新增电源按钮，点击弹出 **关机 / 重启** 选项，确认后调用后端 `/system-power`（携带 `X-K40-Action-Token`），由 `server.py` 执行 `systemctl poweroff` 或 `systemctl reboot`；保留高风险操作确认流程。
17. **底部导航栏顺序设置**：桌面设置新增“底部导航栏”项，提供“返回 · 主页 · 最近任务”和“最近任务 · 主页 · 返回”两种排列，使用 `k40desk.nav.order` 持久化，切换后立即生效；最右侧屏幕键盘按键位置始终不变。
18. **控制中心升级**：补充媒体音量滑块与静音（当前无音频输出设备，仅调节桌面内网页媒体音量并记忆设置）、截屏、录屏、勿扰模式、关闭屏幕、锁定屏幕、移动数据、Wi-Fi、桌面设置、刷新状态等快捷控制；新增性能模式、网络连接、存储与系统、飞牛守护状态卡片，并显示录屏状态。
19. **便签应用**：新增便签应用，支持新建、编辑、删除、搜索、置顶与自动保存；便签数据由本机 K40 控制服务持久化，重启后仍保留。
20. **时钟与日历（农历 / 万年历）**：新增时钟应用，包含时钟、秒表（计次）、倒计时（结束发送桌面通知）、日历；日历支持农历、二十四节气、传统节日、生肖与 1901–2100 年“万年历”跳转与日程记录；桌面日期后显示农历，点击主屏时间大标题打开时钟，点击日期或星期打开日历。
21. **计算器**：新增普通与科学计算器，支持括号、百分比、幂及常用函数，支持计算历史记录。
22. **剪贴板**：新增剪贴板应用，与终端共享剪贴板（`/tmp/k40-desktop-clipboard`），支持读取当前内容、编辑保存、查看最近复制历史与清空历史。
23. **传输任务与下载入口**：新增“传输任务”应用，显示实时上传/下载网速、局域网地址与外接存储信息，并提供飞牛“下载中心”入口；主屏新增“下载”应用，直接打开 `/apps/download/`。
24. **分屏 / 小窗**：原生应用标题栏新增分屏按钮，可选择第二个原生应用在下半屏同时显示，实现便签、时钟、计算器、浏览器、截屏录屏、剪贴板、传输任务、通知中心等应用的分屏同时使用。
25. **截屏与屏幕录制**：新增“截屏录屏”应用，支持截取当前屏幕、保存、缩略图预览、查看与删除；录屏由失败的 `ffmpeg kmsgrab` 改为通过 Chromium CDP screencast 采集桌面合成后的真实帧并编码为 **720×1600、约 20fps 的 H.264 MP4**，最长 3 分钟，静止画面保持时间轴，停止后等待编码完成再弹出预览；修复录屏花屏，并支持控制中心快速开始/停止与通知记录。
26. **浏览器能力完善**：浏览器支持内嵌浏览与桌面内全屏“网页面板”两种方式，“新窗口打开”改为桌面内全屏网页面板（支持关闭/后退/前进/刷新），修复 kiosk 下 `window.open` 无反应与窗口表现不一致；扩展对子框架移除 `X-Frame-Options` 与 `Content-Security-Policy` 嵌入限制；首页改为内置必应起始页 `bing.html`，修复必应空白，首次打开默认进入必应；顶部地址栏支持网址/搜索词/前往/收藏，提供快捷入口、书签、最近浏览，底部固定“前进 / 后退 / 刷新”图标工具栏。
27. **虚拟键盘与输入法桥接**：输入法扩展（K40 IME Bridge）向跨域网页与同源子页面注入桌面虚拟键盘，支持百度、必应、飞牛页面等输入框点击后自动弹出并输入中英文；右下角键盘图标通过桌面广播切换外部页面与飞牛页面键盘的显示/收起；修复飞牛页面输入框被整屏键盘占满、同源子页面重复创建虚拟键盘的问题。
28. **终端键盘问题修复**：修复打开终端点击底部“输入命令”输入栏后键盘自动缩回、键盘弹起瞬间误触按键的问题。根因是键盘覆盖输入栏后 finger-up 合成鼠标点击落到空格键导致输入框失焦；修复为桌面根页面同步添加 `body.k40-vk-open`、IME 扩展在捕获阶段吞掉 `mousedown/mouseup/click`、`terminal.css` 为输入栏增加随 `--k40-vk-height` 变化的底部内边距。
29. **通知中心修复与完善**：聚合桌面本地提醒与服务端系统通知历史，顶部通知灵动岛与角标显示未读数量、类型图标、标题与时间；每条通知新增 **× 单条删除**，顶部“清空全部”同时清空本地提醒与服务端历史；后端新增 `/notifications-action` 的 `delete` 与 `clear` 操作；修复“清空全部”按钮文字换行，并支持勿扰模式。
30. **界面可读性与操作引导**：统一提升系统概览副标题、通知类型/时间标签、应用列表说明等小字号至 22–24px，优化按钮触控尺寸；桌面设置新增“操作说明”卡片，说明控制中心、拖动排序、时间/日历、主屏应用管理、底部导航栏与锁屏手势。

### 4. 性能、监控与系统优化

31. **桌面后台轮询降载**：`/screen-event` 轮询由 250ms 调整为亮屏 1s、熄屏 500ms（保证亮屏瞬间锁屏及时绘制）、页面隐藏 3s；`/panel` 刷新由 3.5s 调整为亮屏 6s、熄屏 20s、页面隐藏 30s，降低空闲 CPU 占用与常驻唤醒。
32. **Chromium 启动与缓存优化**：桌面浏览器使用独立 128MB 磁盘缓存（`/tmp/k40-chromium-cache`），关闭后台网络、组件更新、同步、崩溃上报与域名可靠性请求，启用 `metrics-recording-only`，并配置 Mesa/freedreno 库路径与 Vulkan ICD；清理旧版 Chromium Cache / Code Cache。
33. **日志与备份自动清理**：`/etc/logrotate.d/rsyslog` 增加 `maxsize 10M`、`rotate 2`；新增 `/usr/local/bin/k40-prune-backups` 并在 `k40-backup.service` 中通过 `ExecStartPost` 自动清理旧部署备份：内核部署快照保留最近 1 份，其余带时间戳的部署/配置备份每组保留最近 2 份，不触碰非时间戳备份。
34. **磁盘空间与旧库清理**：清理 `/var/tmp/official_clip`（约 1.5GB）、`/var/tmp/k40-usbnet-extract` 等临时目录；执行 `apt-get clean`、清除旧日志轮转文件、移除旧版 `libglapi-mesa`（保留当前 Mesa 25.0.7），避免与现有 GPU 渲染库混存。
35. **桌面服务启动依赖整理**：整理 `k40-desktop.service`、`k40-desktop-gate.service` 依赖声明与启动先后关系，移除会与默认目标冲突的 `Conflicts=` 配置，明确 `Wants=systemd-user-sessions/trim_nginx/k40-desktop-browser` 与 gate 在桌面之前启动，避免启动事务中桌面任务被丢弃，并保留 Weston `Nice=-10` 优先级配置。
36. **开机与运行日志清理**：`k40-desktop-prepare` 停止 guard 后补充 `systemctl reset-failed k40-fnos-guard.service`，避免桌面重启后 guard 残留 failed 状态；注释内建 zram 与未编译 raid456 的 modules-load 加载项；新增 `systemd-networkd-wait-online.service.d/10-k40-wait-online.conf`（`--any --timeout=5`、`TimeoutStartSec=15s`）保护其他机型不因 rawip/mhi 接口等待 120 秒。实机重启后 `systemctl is-system-running` 为 `running`、failed 单元为 0。
37. **首次启动与系统完整性修复**：V3.0.0 包内恢复 `k40-fn-identity-fix`、`k40-ssh-keygen`、`k40-rmtfs-seed` 三个首次启动服务及启用软链；保留 `k40-appcenter-permfix`、四网 APN（含广电 `Broadnet`）、`k40-fnos-root` 标记与默认 `combo` 桌面启动模式。

### 5. V3.0.0 镜像重制与保留内容

38. **基于当前实机重新提取与 boot 重打包**：从 2026-12-28 运行中的 K40 fnOS 实机只读导出完整系统盘，在电脑副本完成清理、校验后重新制作 `fnos-rootfs.tar.gz`（约 2.8GB gzip / 约 7.0GB 解压）；通用 `boot-fnos-generic.img` 使用 V2.3.2 通用 initramfs/dtb 与 **#48 内核**重新打包，保留 Android boot v2 头关键字段 `header_size`、`dtb_size`、`dtb_addr`，并校验 kernel/ramdisk/DTB 一致性。
39. **保留应用本体与默认配置**：桌面、终端、浏览器、截屏录屏、日历、通知、相册/媒体、QNN/AI、GPU 监控、UPS/温控/移动守卫、zram、USB 网络、SMB 自动共享等应用本体与依赖均保留；`trim.photos`、`trim.media` 预装应用本体；`ups-policy.json`、`thermal-policy.json`、`mobile-guard.json`、`smb-auto.json` 恢复通用默认配置。

### 6. 包内组件

- **`payload/boot-fnos-generic.img`**：Linux **7.2.2-alioth #48** 内核 + V2.3.2 通用 initramfs/dtb；initramfs 按 GPT `PARTLABEL=fnos_root` 查找根分区，不硬编码 `/dev/sda36`；保留隐藏 Android 第二 UFS LUN 逻辑、USB NCM/ACM 救援 shell、Venus、Adreno 650、ath11k Wi-Fi、蓝牙、音频/触控、快充、SDX55M 基带、lockless md bitmap 等已验证驱动/补丁。
- **`payload/fnos-rootfs.tar.gz`**：清理后的 fnOS 系统快照（不包含 `/vol1` 个人文件/照片/应用数据与私有日志），内置 #47 新增内核模块、GPU 硬件渲染与桌面/终端/浏览器/截屏录屏/GPU 监控/电源与系统更新。
- **`tools/` 与安装脚本**：`adb.exe` 及 DLL、`tools/arm64/busybox`、`precheck.sh`、`restore_rootfs.sh`、`write_boot.sh`、`安装飞牛.bat`、`安装飞牛.ps1`。
- **`V3.0.0-更新说明.md` / `V3.0.0-下载与合并说明.txt`**。

### 7. 关于第三方应用与相册 AI

- **DDNS-GO、fygo-browser（浏览器）、迅雷**等后续安装的第三方应用不预装，刷机后需在飞牛应用中心重新安装；`fnos_vol` 分区不会被本包修改。
- **相册 `trim.photos`、媒体 `trim.media` 已预装**应用本体，刷机后无需重装；GPU 加速所需 Adreno/Venus 固件、Mesa/Freedreno 与系统服务均已内置；全新 `/vol1` 存储池首次使用相册 AI 时，按提示在应用中心重新下载/安装相册 AI 模型即可恢复人脸/分类/CLIP 等能力（QNN 运行时与系统服务已在系统盘内置）。

---

## 五、安装后的联网与登录

- 有线/USB 网络：`usb0` 固定地址 `172.16.42.1/24`，可用于救援或直连电脑。
- 局域网访问：用手机当前局域网 IP 访问 `:5666` / `:5667`；可在路由器后台查看 IP。
- 默认账号：`admin`；默认密码：`admin1234567891011`。首次登录后请修改密码。
- 原机 WiFi 不会随包带入；进入系统后请自行连接你的 WiFi。
- 移动网络：rootfs 不携带任何人的 IMEI/EFS；首次启动由 `k40-rmtfs-seed.service` 从本机 `modemst1/modemst2/fsg/fsc/mdm1m9kefs1/2/3` 分区读取到 `/var/lib/rmtfs`。MHI 枚举可能需要 20~90 秒，请耐心等待。
- fnOS 授权文件与 machine-id 已重置，首次启动自动生成唯一设备 ID；如页面提示激活/登录，请按页面提示操作。
- AI 模型与大体积资源默认位于 `/vol1`；全新存储池需在应用中心重新下载/安装相册 AI 模型，QNN 运行时与系统服务已在系统盘内置。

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
5. 手机长期插电做 NAS 时注意散热与电池安全；建议开启 UPS 充电上限/USB 直供并做好数据备份。
6. 温控 56°C 强制限制与 66°C 重启阈值、断电恢复等既有策略保留在包内，建议按需在实机验证。
7. 刷机包不包含任何人的私人文件；请勿公开分享你自己的 EFS/基带备份、WiFi 密码或 SSH 私钥。
8. 首次启动后建议修改默认密码并检查 fnOS 激活状态。
9. V1.0.0、V2.1.0、V2.2.0、V2.3.2 Release 及其附件保持不变；V3.0.0 为基于 2026-12-28 最新实机快照清理后的通用更新版刷机包（含 #46/#47/#48 内核修复、K40 触屏桌面 GPU 渲染与完整更新、终端/浏览器/录屏、GPU 负载监控、性能/缓存优化与隐私清理强化）。