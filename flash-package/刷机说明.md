# Redmi K40（alioth）飞牛 fnOS V3.1.0 完整刷机包说明

> 适用机型：Redmi K40 / K40 5G / POCO F3 / Mi 11X（代号 **alioth**，骁龙 870）  
> 版本：**V3.1.0**（基于 2026-12-30 当前 K40 实机 fnOS 重新只读提取，在电脑副本清理个人数据后制作；内置到 #49 内核的全部最新修复与桌面/音频/媒体/温控更新，**刷机后无需再运行 BAT**）  
> 内核：**Linux 7.2.2-alioth #49**（`CONFIG_GPIO_SHARED_PROXY=y`，通用启动镜像 + rootfs 模块同步更新）  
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
3. `fnos_vol` 不会被安装包格式化或写入；已有数据会保留（本刷机包不包含任何人的 `/vol1` 个人文件）。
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
7. 脚本通过 USB 流式传输约 2.8 GB 的 `payload\fnos-rootfs.tar.gz` 到 `fnos_root`，成功后把 `payload\boot-fnos-generic.img`（#49 内核）写入目标槽位 `boot_a` 或 `boot_b`。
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
  - 启用 zram、电源键/UPS、状态栏、控制台固定标题、四网 APN、应用中心权限守护、GPU 负载监控、QNN/AI 加速、K40 桌面、声卡路由初始化等服务。
- 进入飞牛 Web 后，在【存储空间】中选择 `fnos_vol` 对应磁盘/分区创建存储池。存储池创建后，`k40-assemble-md.service` 会按 `PARTLABEL=fnos_vol` 自动组 md 阵列。

---

## 四、V3.1.0 主要更新与新增功能（相对 V3.0.0）

> 详细逐项说明另见包内 `V3.1.0-更新说明.md`；V3.0.0 已有的全部功能与修复继续沿用。

### 1. 内核与启动

1. **内核 #49**：保留 `speaker-amp@40/41` 的 GPIO reset（TLMM 114），将 `CONFIG_GPIO_SHARED_PROXY` 改为 `=y` 内建 `gpio-shared-proxy`，修复 Arch Linux 缺少模块导致 CS35L41 探测失败和无声。
2. **修复 systemd-modules-load 失败**：`k40-gpio-shared-proxy.conf` 注释已内建的 `gpio-shared-proxy` 加载项，避免 `EINVAL`。
3. **USB DHCP 不阻塞开机**：`k40-usbnet-dhcp.service` 改为 `Type=simple`，20 秒 carrier 等待后台化。
4. **Arch Linux 启动清理**：注释 Arch 根分区 `/etc/modules-load.d/k40-osm-l3.conf`，失败单元清零，声音恢复正常。

### 2. 桌面与交互

5. **系统状态 Wi-Fi 完整功能**：开关、扫描、连接、断开、已保存网络、忘记网络、隐藏网络；修复 Dock 进入“系统状态”标题错误，区分控制中心与系统状态图标。
6. **系统状态移动网络板块**：移动数据开关、基带注册、运营商、网络制式、信号强度、配置、数据接口与 IPv4；支持重连、重启基带、5G/4G 优先、APN 选择保存。
7. **控制中心长按跳转**：仅 Wi-Fi/移动网络磁贴生效，长按时间最终 **1.2 秒**，跳转到系统状态对应 `#status-wifi` / `#status-mobile` 板块。
8. **CPU / GPU 状态统一**：桌面悬浮钮新增 CPU 占用；系统概览“CPU 状态”显示占用百分比 + 整数温度，GPU 温度只保留整数；后端新增 `/proc/stat` 占用计算。
9. **桌面功能包**：保持亮屏（关闭/30 分钟/常亮）、电池与充电详情、充电功率悬浮钮、自定义 1080×2400 壁纸、系统状态快捷导航、布局备份与恢复。
10. **截屏/录屏悬浮条**：半透明悬浮条，截图、开始录屏、暂停/继续/停止；全屏任意位置可拖动（无 8 点手柄，8px 防误触，自动保存位置）；暂停时间不计入视频时长。
11. **截屏/录屏时序**：截图延迟 1 秒且静默；录屏 3 秒倒计时可取消，截图前自动隐藏悬浮条。
12. **桌面 CPU 占用优化**：`k40-gpu-load.py` 缓存 DRM fd、15 秒扫描/2 秒采样；面板轮询 6s→8s，值不变跳过 DOM 重绘；实测 20 秒平均约 6.3%。

### 3. 音频

13. **声卡路由初始化与 +6dB 增益**：`k40-audio-init` 配置 `TERT_TDM_RX_0 Audio Mixer MultiMedia1`，CS35L41 `LCV/RCV Digital PCM` 817→865；删除控制中心旧“无音频输出”提示。
14. **移除旧 `/etc/asound.conf`**，避免历史 ALSA 配置干扰。

### 4. 媒体播放

15. **本地兼容转码框架**：HEVC Main10 4K → H.264 + AAC（libx264），`/media-info`、`/media-prepare`、`/media-photo-info`，缓存 `/var/cache/k40-media/`，nginx `/k40-media/` 支持 Range。
16. **相册播放修复**：`/media-photo-info` + 前端 fetch 桥接自动切换到兼容缓存；H.264 视频直接播放；搜索框输入法同步修复。
17. **影视 App 播放修复**：新增 `/v-stream-proxy`，nginx `/v/api/v1/stream` 代理，HEVC range 请求 alias 兼容缓存；`mediasrv.conf` 设置 `gpu.enable=false`、`cpu.allowDecoding=true`。
18. **飞牛 fnOS 文件管理播放修复**：`observeFrameMedia` / `mediaCheckVideo` 自动识别 `/download/...` 视频并调用兼容转码缓存，预览窗口正常播放。
19. **多应用音频竞态修复**：`/media-audio-prepare` 增加 `exclusive` 宽限与 AudioService 重置；跨应用自动暂停旧视频，快速切换不卡 0 秒、不混音。

### 5. 输入法

20. **同源 iframe 输入法桥接修复**：`ime-extension/boot.js` 给所有子 frame 打 `data-k40-vk-ext` 标记，修复相册、影视、fnOS 同源 iframe 输入框无法唤起虚拟键盘；文件/应用中心搜索及飞牛设置桥接正常。

### 6. 充电与温控

21. **5V/2A DCP/CDP 充电修复**：`k40-ups-policy` 新增 `ensure_normal_dcp_charge()`，识别 DCP/CDP 时将 FCC 设为 1.8A，实测约 1.79A @ 4.18V。
22. **温控权重**：CPU 30%→20%，GPU 10%→20%；当前 CPU 20%、GPU 20%、电池 20%、主板 15%、基带 10%、充电 IC 10%、Wi-Fi 5%。
23. **加权温控阈值**：限制 **50℃**、强制 **58℃**、重启 **66℃**（2℃ 滞回、30 秒冷却、限制停充、强制停后台任务并暂停 Docker、重启 300 秒冷却）。
24. **单模块阈值下调 5℃**：基带 73/83/91℃、Wi-Fi 70/80/90℃、主板 67/77/87℃；CPU/GPU/电池/充电 IC 不变。
25. **温控通知触发快照**：`k40-thermal` 生成 `last_trigger` 快照，`k40-notify` 使用触发时温度而非实时温度，修复通知温度不一致。

### 7. 维护与兼容性

26. **转码缓存 7 天清理**：新增 `k40-media-cache-clean` 脚本/服务/定时器，每天 00:00 执行，`Persistent=true`，只删 7 天前缓存并防重入。
27. **应用中心权限兼容**：`trim_app_center.service` 通过 `k40-nperm-shim.conf` 预加载 `k40_nperm_shim.so`，保留 `k40-appcenter-permfix.service`。
28. **管理员权限规则**：新增 `/etc/sudoers.d/k40-admin`（`admin` 免密 sudo，权限 440）。

### 8. 镜像重制与已知限制

29. **镜像重制**：从 2026-12-30 当前实机只读提取 rootfs 并在电脑副本清理，通用 `boot-fnos-generic.img` 使用 V3.0.0 通用 initramfs/DTB + #49 内核重打包；rootfs 约 7.0 GiB 解压、约 2.8 GB gzip。
30. **保留与限制**：保留普通用户应用与默认配置，不预装 DDNS-GO/fygo-browser/迅雷等第三方应用；已知限制：影视封面缩略图仍为空、fnOS 授权页可能提示“文件权限被删除”、xgplayer 播放结束直接 `video.play()` 边界可能报错，不影响主播放流程。

### 9. 包内组件

- **`payload/boot-fnos-generic.img`**：Linux **7.2.2-alioth #49** 内核 + V3.0.0/V2.3.2 通用 initramfs/DTB；initramfs 按 GPT `PARTLABEL=fnos_root` 查找根分区，不硬编码 `/dev/sda36`；保留 USB NCM/ACM 救援 shell、Venus、Adreno 650、ath11k Wi-Fi、蓝牙、音频/触控、快充、SDX55M 基带等驱动/补丁。
- **`payload/fnos-rootfs.tar.gz`**：清理后的 fnOS 系统快照（不包含 `/vol1` 个人文件/照片/应用数据与私有日志），内置 #49 模块、GPIO 代理、Wi-Fi/移动网络面板、截屏录屏悬浮条、兼容转码、输入法桥接、充电与温控更新。
- **`tools/` 与安装脚本**：`adb.exe` 及 DLL、`tools/arm64/busybox`、`precheck.sh`、`restore_rootfs.sh`、`write_boot.sh`、`安装飞牛.bat`、`安装飞牛.ps1`。
- **`V3.1.0-更新说明.md` / `V3.1.0-下载与合并说明.txt`**。

### 10. 关于第三方应用与相册 AI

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
6. 当前温控阈值：加权限制 50℃ / 强制 58℃ / 重启 66℃；单模块基带 73/83/91℃、Wi-Fi 70/80/90℃、主板 67/77/87℃；请按需在实机验证。
7. 刷机包不包含任何人的私人文件；请勿公开分享你自己的 EFS/基带备份、WiFi 密码或 SSH 私钥。
8. 首次启动后建议修改默认密码并检查 fnOS 激活状态。
9. V1.0.0、V2.1.0、V2.2.0、V2.3.2、V3.0.0 Release 及其附件保持不变；V3.1.0 为基于 2026-12-30 最新实机快照清理后的通用更新版刷机包（#49 内核 + 桌面网络/交互增强 + 音频/媒体修复 + 充电与温控更新）。