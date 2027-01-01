# 注意事项与限制

请在刷机前完整阅读。本项目是非官方社区移植，不是小米或 fnOS 官方支持的产品。

## V3.2.0 补充注意事项

- **摄像头**：四路均使用主线 V4L2/CAMSS + libcamera 软 ISP，预览目标 30fps，实际帧率随环境亮度与浏览器解码负载波动；离开相机 App 或空闲 25 秒自动释放摄像头。若某路异常，可查看 `/var/log/k40-cam-stream-<key>.log` 与 `dmesg`。
- **GPS 定位**：室内或无卫星信号时无 fix 属正常；定位关闭后 `/location` 返回 `enabled=false`、gpsd 不输出 TPV。第三方应用通过 `127.0.0.1:2947` 或 `/run/gpsd.sock` 读取。
- **通话音频**：语音由系统 q6voice/CS-Voice 直接处理，依赖 `k40-voice-audio` 在通话期间运行；异常时查看 `/var/log/k40-voice-audio.log`。
- **Venus 转码**：不要在一路 Venus worker 仍持有 `/dev/video14/15` 时重启 `mediasrv`；频繁关闭/重开 4K 转码会话可能触发固件 watchdog，建议单路播放并等待播放结束，必要时回退软件兜底库 `k40-mediasrv-hevcsoft.so`。

---

## 一、设备与版本兼容性

- **仅适用于 Redmi K40 / K40 5G / POCO F3 / Mi 11X（代号 alioth，骁龙 870）**。
- 需要已解锁 Bootloader，并能进入 TWRP Recovery 使用 ADB。
- 已验证环境：fnOS **1.2.1011**、内核 **Linux 7.2.2-alioth #16**。
- 其他 fnOS 版本可能更改前端资源名/哈希、服务路径或 API，BAT 不一定适用；升级后请先查看新版本说明并备份。
- 不同批次的 alioth 屏幕、触摸、传感器或射频校准可能略有差异，无法保证每台机器所有外设行为完全一致。

---

## 二、分区与刷机风险

- 本刷机包是 **方案 1**：不会自动创建、切割、扩容或格式化分区。
- 刷机前必须自行准备：
  - `fnos_root`：ext4，**最低 12 GiB**，建议 ≥ 24 GiB；安装时会清空该分区内容；
  - `fnos_vol`：用于存储池，安装包不会格式化或写入；建议空盘/未格式化。
- 分区名必须严格匹配 GPT `PARTLABEL`；写错名字会导致检查失败。
- 刷机会覆盖目标槽位 `boot_a` 或 `boot_b`；脚本会先备份原镜像，但请自行确认备份已成功生成。
- `fnos_root` 中已有系统会被清空；`/vol1` 用户数据不会自动迁移，需要另行备份/拷贝。
- 传输 rootfs（约 2.8 GiB）时不要拔 USB；中途失败可能需要重新运行安装包。
- 安装包不会刷写基带/射频分区，但会使用这些分区中的本机数据；请勿用其他机器的 EFS 备份覆盖本机。

---

## 三、启动槽位与回退

- **A 槽**：正常开机通常进入 fnOS；若仍进入 Android，检查当前活动槽。
- **B 槽**：K40 正常开机可能不加载 B 槽；关机后长按 **音量上 + 电源键** 走 Recovery 路径启动。若停在 fastboot，也用该组合键。
- **切回 Android**（例如只刷了 B 槽、A 槽仍保留 Android）：
  1. 重启到 fastboot；
  2. 电脑执行 `fastboot --set-active=a`；
  3. `fastboot reboot`。
- 启动异常时，可在 TWRP 中用 `backup\<时间戳>\boot_X.before.img` 写回对应 boot 分区。
- 不要同时覆盖两个槽位的 boot，否则可能失去 Android 回退入口。

---

## 四、默认账号与隐私安全

- 默认账号公开为 **`admin` / `admin1234567891011`**；**首次登录后必须立即修改密码**，并同时修改 SSH 密码。
- rootfs 已清理：原机 WiFi 配置/密码、SSH `authorized_keys`、SSH 主机密钥、旧 machine-id、NetworkManager 状态、IMEI/EFS/基带校准、相册数据库、日志、旧备份等。
- 首次开机自动执行：
  - `k40-ssh-keygen.service`：生成新的 SSH 主机密钥；
  - `k40-rmtfs-seed.service`：从**本机** `modemst1/modemst2/fsg/fsc/mdm1m9kefs1/2/3` 分区读取到 `/var/lib/rmtfs`，保留本机 IMEI/校准；
  - 新的 machine-id 与 fnOS 授权首次启动时重新生成。
- 如果首次启动提示 fnOS 激活/登录，请按页面指引完成；移除旧授权文件是为了避免把原设备授权信息带入公开镜像。
- 原机 WiFi 不会带入刷机包；进入系统后自行连接 WiFi。
- **不要公开分享**自己的 EFS/基带备份、IMEI、WiFi 密码、SSH 私钥、`/var/lib/rmtfs` 或 `mhi-efs` 文件。
- 默认 USB 共享网卡 `usb0` 为 `172.16.42.1/24`；在公共网络使用时注意修改默认密码与 SSH 暴露范围。

---

## 五、功能相关限制

### 1. 移动网络

- MHI 枚举通常需要 20–90 秒；首次开机或重启后“正在搜索/注册网络”一段时间属正常现象。
- 5G 注册在部分地区可能被网络拒绝，或 5G 小区消失后模组卡在无注册状态且不自动回落；新版 BAT 会在持续异常 30 秒后强制切 LTE 恢复（旧版为 120 秒），若写回 5G 后再次掉网会锁定 LTE。
- APN 为通用 `cmnet` / `ctnet` / `3gnet`，特殊运营商/物联网卡可能需要手动调整 APN。
- 无 SIM、欠费、频段不支持或射频校准损坏时无法注册；脚本不能修复硬件/校准问题。
- 如果长时间无服务，检查 SIM、飞行模式、APN，重启 `k40-modem-mode.service` 或整机。

### 2. fnOS 系统升级

- 在 fnOS 内点击系统升级可能覆盖 `/usr/trim/www/assets`、nginx 配置、系统服务与 getty 配置，导致 BAT 补丁（CPU/GPU 显示、状态栏、UPS、进程修复、控制台固定标题、应用中心权限修复等）失效或页面结构不匹配。
- 建议：升级前备份配置；升级后**重新运行 BAT**；若新版前端哈希/结构变化，需要等待补丁适配。
- 升级还可能覆盖 `trim_nginx.service.d/20-k40-shared-tmp.conf` 或 `k40-modem-mode.service.d/10-k40-fast-recover.conf`；重新运行 BAT 会恢复。不要手动删除已有唯一 `/etc/device_id`/`machine_id`，重跑会保留它们。
- 升级也可能覆盖 `k40-assemble-md.service` 等底层修复，导致存储池启动等待；重新运行 BAT 不能恢复所有底层服务，必要时重刷 rootfs 并重新配置。

### 3. UPS / 充电策略

- 充电上下限、直供策略依赖 K40 内核的 power_supply sysfs 接口；不同内核/硬件状态下读数可能有偏差。
- 建议保持 `chargeMin < chargeMax`；把两者设成同一值会失去回差，电量在阈值附近可能频繁切换充电/停止。
- USB 直供阈值与充电上限捆绑，修改充电上限会同步修改直供阈值。
- “达到充电上限后直供、电池几乎不充不放”是软件估算控制（基于 FCC=500mA、ICL 动态范围和 EMA 平滑），电池仍可能因负载波动有少量充放电。
- 低电量通知依赖 fnOS 通知服务；如果通知服务异常，仍会按策略执行 2 分钟后关机。
- 2 分钟倒计时期间若插回充电器/电量回升，按脚本策略可能取消关机；请以实际运行日志为准。
- 长期插电使用务必注意散热和电池鼓包风险；本方案不是专业 UPS 硬件替代品。

### 4. 显示与资源管理

- CPU/GPU 型号、架构、核心数、内存规格/频率来自系统接口和硬件映射；部分 fnOS 页面可能仍显示默认文本。
- 资源管理进程列表修复后，“硬盘读写”列显示 `0` 或 `-` 是 K40 内核对 `/proc/<pid>/io` 限制导致的，属于正常现象。
- 修改 `resmon_service` 二进制依赖具体版本偏移 `0x105ae0`；若 fnOS 更新该二进制，脚本会检测到字节不匹配并中止，避免损坏文件。

### 5. USB OTG 与其他硬件

- K40 的 USB OTG 在 fnOS 下可用，可接键盘、鼠标、U 盘等；高功耗设备建议使用带外接供电的 Hub。
- 同时使用 OTG 设备与充电时，受 USB 角色与供电限制，可能出现供电不足或直供策略变化。
- 相机、红外、NFC、指纹、传感器等手机外设未作为 NAS 核心功能验证，不保证可用。

### 6. 控制台固定标题

- 固定标题依赖 tty1 和 `/dev/vcsa1`，只影响手机物理屏幕；不保证在非 tty1 控制台、串口或图形界面环境下生效。
- 需要 `getty@tty1.service.d/override.conf` 中的 `agetty` 带 `-i`，否则登录提示可能再次清屏；安装脚本会自动补充，但 fnOS 升级可能重置该文件，需重新运行 BAT。
- 固定区域按当前 `/etc/issue` 解析，最多保留 7 行 logo 和约 14 行标题；如果系统版本改变 `/etc/issue` 格式，可能导致部分字段不显示，需更新脚本。
- 如果 fnOS 升级更改了 getty 单元结构或控制台设备名，补丁可能失效，需适配后重新安装。

### 7. 应用中心安装包权限修复

- 默认只监控 `/vol1/appcenter-downloads/*-tpk`、`/vol1/@appcenter/@appdata/@appmeta` 下的 DDNS-GO 目录，以及 `/vol1/@appshare`、`/vol1/@appshare/fnosBrowser`；存储池不在 `/vol1` 或其他应用在别的路径时需自行调整。
- 仅修复目录/可执行文件缺少 `x` 位导致的 `permission denied`，不能解决只读挂载、磁盘满、文件损坏、所有者错误或 SELinux 等其他安装错误。
- 权限修复在后台以 inotify 事件加 1 秒兜底轮询运行，会遍历目标目录；通常 CPU 占用很低，但目录中文件数量极大时可能增加开销。
- 该修复不替代应用自身的安装脚本；若安装包声明不兼容或依赖缺失，仍会按应用中心日志报错。

---

### 8. FN Connect 与设备唯一 ID

- `/etc/device_id` 和 `/usr/trim/etc/machine_id` 必须每台设备唯一，不能从其他设备或备份镜像克隆；重复 ID 会触发云端 `Got Account Unbind` 与 `401`。
- 从旧镜像/旧 BAT 首次升级时会生成新 ID 并重启 `accountsrv`、`trim_connect`，需要在 FN 页面退出账号并重新登录一次；之后重复运行 BAT 不会再次轮换。
- `/usr/trim/etc/machine_id` 默认带 immutable 属性；手动修改前需要 `sudo chattr -i`，改完再恢复 `chattr +i`，否则 `Operation not permitted`。
- `PrivateTmp=false` 是解决 `Ngx status: 100000101` 的关键；fnOS 大版本升级若重建 `trim_nginx.service.d` 目录，需要重新运行 BAT。
- 该修复不解决上游宽带/移动网络断开、DNS 故障或 fnOS 官方账号服务异常。

### 9. 基带 5G 自愈

- 30 秒阈值只是缩短“卡死后强制回落 LTE”的等待时间，无法让弱 5G 信号变好，也不能绕过运营商对 5G NR 注册的拒绝。
- 若写回 5G 后再次发生 `state=4/tech=0`，`k40-modem-mode` 会在本轮开机内锁定 LTE；重启后恢复 5G 优先。
- 如果当前系统没有安装 `k40-modem-mode.service`，BAT 只写入 drop-in 并跳过重启，不会影响其他服务。
- 需要最稳定的 FN 远程时，建议直接把基带固定为 LTE；LTE 下 IPv6、DDNS 和 FN Connect 都可正常工作。

---

## 六、功耗与发热

- 测试设备待机、熄屏、USB 供电时，USB 输入侧整机平均功耗约 **2.0–2.4 W**（约 2.14–2.24 W）。
- `pm8150b-charger/current_now` 读数约为实际输入电流的 1/5，直接使用未校准读数会严重低估功耗。
- 亮屏、WiFi 传输、存储读写、GPU 转码、外接 OTG 设备会显著提高功耗与温度。
- 手机无主动散热，长时间高负载会降频；以上数据仅供测试参考，不构成续航/功耗保证。

---

## 七、发布包拆分与校验

- 完整刷机包超过 GitHub 单文件 2 GiB 限制，Release 中拆分为 `K40-fnOS-flashpkg.zip.001` 与 `.002`。
- 下载后必须先合并再解压：
  ```bat
  copy /b K40-fnOS-flashpkg.zip.001 + K40-fnOS-flashpkg.zip.002 K40-fnOS-flashpkg.zip
  ```
- 合并后 ZIP 内仍有 `payload\checksums.sha256`，安装脚本启动时会自动校验 `fnos-rootfs.tar.gz` 与 `boot-fnos-generic.img` 的 SHA256。
- 校验值见 [CHECKSUMS.md](CHECKSUMS.md)。

---

## 八、其他

- rootfs 中 Samba 状态库、qBittorrent 配置、共享配置等已重置为首次初始化状态；首次启动后相关服务会自动重建，如共享访问异常请重启服务或重启系统。
- 首次启动可能比后续启动略慢（生成 SSH 密钥、初始化 modem 数据、重建服务状态）。
- 本项目不附带商业授权；第三方固件、驱动源码、`plink.exe`（PuTTY）等遵循各自原始许可。
- 刷机、修改系统分区可能导致变砖、丢失数据或基带异常；继续操作即表示你已备份并自行承担风险。