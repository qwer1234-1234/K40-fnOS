# Redmi K40（alioth）飞牛 fnOS V3.2.0 完整刷机包说明

> 适用机型：Redmi K40 / K40 5G / POCO F3 / Mi 11X（代号 **alioth**，骁龙 870）  
> 版本：**V3.2.0**（基于 2027-01-01 当前 K40 实机 fnOS 只读提取，在电脑副本清理个人数据后制作；内置到 #16 内核的全部最新修复与桌面/通信/四摄/定位/NFC/GPU/NPU/OTG 更新，**刷机后无需再运行 BAT**）  
> 内核：**Linux 7.2.2-alioth #16**（集成 Issue #5 写回修复、OTG 设备树修复、四摄与当前系统模块同步）  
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
2. `fnos_root` 必须已经是 ext4；安装脚本不会格式化它；当前 V3.2.0 清理后 rootfs 约 9.3 GiB 解压，建议 `fnos_root` ≥ 24 GiB。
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
7. 脚本通过 USB 流式传输约 `3.6 GB` 的 `payload\fnos-rootfs.tar.gz` 到 `fnos_root`，成功后把 `payload\boot-fnos-generic.img`（#16 内核）写入目标槽位 `boot_a` 或 `boot_b`。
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
  - 启用 zram、电源键/UPS、状态栏、控制台固定标题、四网 APN、应用中心权限守护、GPU 负载监控、QNN/AI 加速、K40 桌面、声卡路由初始化、传感器/自动亮度/自动旋转、四摄驱动加载、NFC 驱动加载、GPS 引擎锁与 gpsd 桥接、IMS/通话音频准备、`nmbd`、Venus 转码等服务和模块。
- 进入飞牛 Web 后，在【存储空间】中选择 `fnos_vol` 对应磁盘/分区创建存储池。存储池创建后，`k40-assemble-md.service` 会按 `PARTLABEL=fnos_vol` 自动组 md 阵列；全新 `/vol1` 挂载后即可使用相册/媒体与第三方应用数据目录。

---

## 四、V3.2.0 主要更新与新增功能（相对 V3.1.0）

> 详细逐项说明与实现路径另见包内 `V3.2.0-更新说明.md` 和 `关键功能实现路径说明.md`；V3.1.0 已有的全部功能与修复继续沿用（Wi-Fi/移动网络状态页、截屏录屏悬浮条、兼容转码、输入法桥接、+6dB 音频、5V/2A 充电修复、温控权重/阈值等）。

### 1. 内核与启动

1. **内核 #16**：合入 Issue #5 重启修复（jbd2 checkpoint 扫描、UFS 等待状态、md-llbitmap 超时唤醒），用于解决持续大文件写入约 2 GiB 后失去响应并重启的问题；`boot-fnos-generic.img` 使用当前实机 #16 内核 + 含四摄/OTG 修复的当前 DTB + V3.1.0 通用 initramfs 重制。
2. **恢复 OTG 模式切换**：`&usb_1_dwc3` 改回 `dr_mode="otg"; usb-role-switch;`，控制面板可切换 `net ↔ host`，实测往返正常。

### 2. 桌面、通信与交互

3. **桌面电话与短信应用**：短信双向收发、同联系人号码归一、会话列表/详情/长按确认删除、新短信自动刷新与灵动岛通知；电话拨号/接听/挂断/通话记录，自动管理通话音频。
4. **通话上行音频修复**：`k40-voice-audio` 配置主麦 `AMIC5 → ADC4(INP5) → TX SWR_ADC3 → DEC0 → TX_CODEC_DMA_TX_3` 与 `TERT_TDM_RX CS-Voice` 路由并保持 `hw:0,1` 语音通路；`k40_imsd.py` 提供最小 IMSD（QRTR service 770），双向语音重启后验证正常。
5. **传感器/自动亮度/自动旋转**：接入 SLPI/HexagonRPCD + `iio-sensor-proxy` + `k40-autosensor`，控制中心提供自动亮度、自动旋转入口。
6. **NFC 接入**：NXP SN100T 通过 `nxp-nci` + `nxp-nci_i2c` + `nci` 模块加载，控制中心新增 NFC 开关磁贴（rfkill 软开关 + 状态显示）；已完成只读读卡验证，不修改卡片内容。

### 3. 四路摄像头

7. **四摄驱动与设备树**：IMX582 主摄（`20-0010`）、S5K3T2 前置（`23-0010`，移植主线 v6 驱动）、S5K5E9 微距（`21-002d`）、IMX355 超广角（`22-001a`）与 DW9800 VCM 全部 probe/出帧，四路 CSIPHY 已启用。
8. **桌面相机应用**：支持主摄/前置/微距/超广角实时切换、实时预览、拍照保存（`/var/lib/k40/camera/`），并优化曝光/亮度、白平衡/偏红灰、画面顺时针旋转、帧率（目标 30fps）与实时延迟显示。

### 4. 定位（GPS）

9. **GPS 修复与双通道接口**：`k40-gps-engine-lock` 设置 QMI LOC `standalone` / `engine-lock none` 并持久化 NMEA 类型；提供 `/location` JSON 接口（`127.0.0.1:17999/location` 或 `/k40-mobile-api/location`，需 `X-K40-Mobile: 1`）和标准 `gpsd`（`127.0.0.1:2947` / `/run/gpsd.sock`）两种调用方式；控制中心有定位开关。室外有星时返回 `fix:true` 与 `gpsd TPV mode:3`，室内无星时返回无定位状态。

### 5. GPU / Venus 与 NPU

10. **Venus 硬件转码修复（v2 加固）**：启用 qcom-va Venus 驱动与 `mediasrv` GPU 转码；`/usr/local/lib/k40-venc-fix.so` 通过 LD_PRELOAD 为每个 HEVC HLS 分片补齐 VPS/SPS/PPS，v2 采用 64 槽 LRU 上下文表、互斥锁及 `write_header/free_context` 生命周期钩子；4K60 HEVC Main10 转 1080p HEVC HLS 六分片完整解码、相册播放通过；保留软件兜底库与回滚。
11. **NPU 加速**：QNN/FastRPC（Hexagon 698 CDSP V66）链路正常，MobileNetV2 分类、SCRFD + MobileFaceNet 验证通过；相册官方 `img2vec`/CLIP 继续使用 CPU 路线（V66 8-bit 量化限制）。

### 6. 维护、应用保留与镜像重制

12. **`nmbd` 开机超时修复**：`nmbd.service` 改为 `nmbd --foreground --no-process-group $NMBDOPTIONS`。
13. **保留并清空第三方应用数据**：随系统盘保留 **DDNS-GO、fygo-browser（浏览器）、迅雷（xunlei）** 三个应用本体，全部个人配置/token/下载/浏览记录已清空；应用自包含在 rootfs `/usr/local/apps/@appcenter|@appdata|@appconf|@apphome|@apptemp|@appshare`，`/var/apps/<app>` 链接已重写到本地路径，不依赖 `/vol1`。
14. **隐私清理与身份重置**：清除手机号、坐标、SSID/密码、旧 NFC UID、旧域名/IP、`/home/anna`、SSH host key、浏览器/应用数据、个人证书密钥、日志缓存等；重建通用 TLS 证书与网络模板；保留通用策略 JSON（UPS/温控/移动守卫/SMB）与 `boot-mode=combo`；首次开机自动生成唯一 device_id/machine_id、SSH host key，并从本机 modem 分区读取基带数据。手机全程只读，未被修改。
15. **镜像重制**：清理后 rootfs 约 9.3 GiB 解压、`payload/fnos-rootfs.tar.gz` 约 `3.6 GB`；`payload/boot-fnos-generic.img` 为 #16 内核通用镜像（`67,944,448` bytes）。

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
2. 仅适用于 K40/alioth；不要刷到其他机型；本包为通用 `fnos_root` 布局，不能直接刷回当前实机 `sda36[/var/lib/fnos/rootfs]`（PARTLABEL=linux / kupfer_root）布局。
3. B 槽启动依赖 Recovery 组合键，正常开机可能进 fastboot。
4. 移动网络/5G 在部分地区需要等待自愈或手动重启；属于社区移植限制。
5. 手机长期插电做 NAS 时注意散热与电池安全；建议开启 UPS 充电上限/USB 直供并做好数据备份。
6. 当前温控阈值：加权限制 50℃ / 强制 58℃ / 重启 66℃；单模块基带 73/83/91℃、Wi-Fi 70/80/90℃、主板 67/77/87℃；请按需在实机验证。
7. Venus 硬件转码注意：不要在一路转码 worker 仍持有 `/dev/video14/15` 时重启 `mediasrv`；避免频繁关闭/重开 4K 转码会话触发 Venus 固件 watchdog，建议单路播放并等待播放结束。
8. GPS 需要室外或窗边有卫星信号才能定位；室内无星时 `/location` 与 `gpsd` 会返回无定位状态，属正常现象。
9. 刷机包不包含任何人的私人文件；请勿公开分享你自己的 EFS/基带备份、WiFi 密码或 SSH 私钥。
10. 首次启动后建议修改默认密码并检查 fnOS 激活状态。
11. V1.0.0、V2.1.0、V2.2.0、V2.3.2、V3.0.0、V3.1.0 Release 及其附件保持不变；V3.2.0 为基于 2027-01-01 最新实机快照清理后的通用更新版刷机包（#16 内核 + 四摄 + 定位 + NFC + 通话/短信 + Venus 硬件转码加固 + OTG + 传感器 + 第三方应用保留）。
