# 常见问题 FAQ

## 刷机与启动

### Q1. 刷完后是新系统，还是登录原来的账号密码？

是新初始化的系统状态。rootfs 已清除原机 WiFi、SSH 密钥、machine-id、授权文件等个人数据，只保留公开的默认本地管理员账号：

- 用户名：`admin`
- 密码：`admin1234567891011`

首次登录后请立即修改。第一次开机可能需要重新连接 WiFi、创建存储池，并按页面提示完成 fnOS 激活/登录（如出现）。

### Q2. SSH 密码是多少？

默认与 Web 登录相同：`admin` / `admin1234567891011`。建议登录后立即修改，且不要把修改后的密码写进脚本或公开仓库。

### Q3. 安装包为什么超过 2 GiB？怎么解压？

GitHub 单文件限制 2 GiB，所以 Release 拆成 `.zip.001` 和 `.zip.002`。先在 Windows CMD 合并再解压：

```bat
copy /b K40-fnOS-flashpkg.zip.001 + K40-fnOS-flashpkg.zip.002 K40-fnOS-flashpkg.zip
```

不要直接解压 `.001`。

### Q4. 刷入 B 槽后普通开机停在 fastboot / 进不去 fnOS？

B 槽正常开机可能不被加载。关机后长按 **音量上 + 电源键**，走 Recovery 路径启动 fnOS。若仍不行，用 TWRP 把 `backup\<时间戳>\boot_B.before.img` 写回 `boot_b`，或重新刷入 A 槽。

### Q5. 别人只单独刷了 B 槽飞牛，怎么快捷切回 A 槽 Android？

在电脑上让手机进入 fastboot（关机后按住 **音量下 + 电源**，或在 fnOS 内以 root 执行 `reboot bootloader`），然后执行：

```bash
fastboot --set-active=a
fastboot reboot
```

A 槽 Android 未被覆盖时会直接回到 Android。注意不要清除或覆盖 `boot_a`。

### Q6. 打开飞牛「系统设置」就报错闪退怎么办？

先运行最新的 `K40-fnOS-allinone-fixes.bat`，它会替换 `Setting-k40hw.js` 与 `index-D1auxRov.js` 并修复 nginx `/k40-assets/` 路径。完成后在浏览器强制刷新（Ctrl+F5）或清缓存。若仍报错：

1. 确认 BAT 输出 `前端与 nginx 渲染配置已生效`；
2. 检查 `/var/backups/k40-allinone/<时间戳>/` 是否有备份；
3. 用 `journalctl -u nginx --no-pager -n 100` 或浏览器控制台查看具体错误；
4. 可先从备份恢复原 `Setting-k40hw.js` 再反馈日志。

### Q7. 在 fnOS 内点击「系统升级」会怎么样？

系统升级会覆盖 `/usr/trim/www/assets`、nginx 配置和部分服务，导致：

- CPU/GPU/内存显示、右侧电量卡片、UPS 设置页面恢复原样；
- 进程列表修复可能失效；
- 底层 K40 服务（如 `k40-assemble-md.service`）可能被覆盖，重启时等待存储池变久。

升级前请备份；升级后重新运行 BAT。若新版前端资源哈希或结构变化，补丁可能需要适配，严重时建议重刷本刷机包。

---

## 联网与功能

### Q8. 重启后一直显示「正在搜索/注册网络」怎么办？

1. 等待 20–90 秒，MHI 基带枚举需要时间；
2. 确认 SIM 卡已插入且未欠费/停机；
3. 再等 1–3 分钟，`k40-modem-mode.service` 会尝试 5G→4G 自愈；
4. 仍无服务时重启模块或整机：
   ```bash
   sudo systemctl restart k40-modem-mode.service
   ```
5. 检查 APN 是否为通用 `cmnet`/`ctnet`/`3gnet`，特殊卡需手动设置；
6. 查看 `journalctl -u k40-modem-mode -u k40-wait-mhi --no-pager -n 100` 是否提示 MHI 未就绪或校准缺失。

### Q9. K40 的 USB 还能接 OTG 设备吗？

可以。fnOS 下 USB OTG 可用于键盘、鼠标、U 盘等。高功耗设备（移动硬盘等）建议使用带外接供电的 Hub；边充电边 OTG 可能受 USB 角色/供电限制。

### Q10. 为什么进程能看到了，但「硬盘读写」列一直是 0 / -？

这是 K40 内核没有提供 `/proc/<pid>/io` 导致的限制。补丁的目的只是让 `resmon_service` 不再报错，从而恢复进程和服务列表；IO 列显示 0/- 属于正常现象。

### Q11. 充电上下限设置成同一个值会怎样？79% / 80% 可以吗？

- 建议保持 `下限 < 上限`。设成同一个值（如 80/80）没有回差，电量在阈值附近会频繁切换充电/停充。
- 79% / 80% 可以使用，回差较小，适合希望维持高电量的场景，但切换会更频繁；长期插电更推荐 60~80% 区间。
- USB 直供阈值与充电上限捆绑；修改上限会同步修改直供阈值。

### Q12. USB 直供模式下电池真的完全不充不放吗？

几乎不充不放，但不是物理零电流。策略会根据 USB 输入能力（约 500mA FCC 与动态 ICL）和负载变化动态调节，并做 EMA 平滑；负载突变时仍可能有少量充放电。它用于减少长期满电和反复循环，不等同于硬件级旁路供电。

### Q13. 低电量通知/自动关机为什么没触发？

检查：

1. UPS 策略总开关是否启用；
2. 关机等待方式是否选为“直到电量不足”；
3. 输入的百分比是否有效且低于当前电量；
4. fnOS 通知服务是否正常；
5. `systemctl status k40-ups-policy.service` 与 `journalctl -u k40-ups-policy -n 100`。

注意：2 分钟倒计时内若插回充电器或电量回升，按策略可能取消关机。

### Q14. CPU/GPU/内存信息显示不正确或不显示？

1. 确认已运行最新 BAT 且输出成功；
2. 浏览器强制刷新（Ctrl+F5）或清缓存，确保加载 `/k40-assets/` 新资源；
3. 检查 `/usr/trim/www/assets/Setting-k40hw.js` 是否存在；
4. 确认 fnOS 版本与补丁匹配（已验证 1.2.1011），大版本升级后可能需要更新补丁。

### Q15. 功耗大概多少？

测试环境（待机、熄屏、USB 供电）USB 输入侧整机平均约 **2.0–2.4 W**（约 2.14–2.24 W）。亮屏、WiFi、存储读写、转码会明显升高。注意 `pm8150b-charger/current_now` 原始读数约为实际输入电流的 1/5，直接用会严重偏低。

### Q16. 还能用原来的 WiFi 吗？

可以，但不会自动带入。首次进入 fnOS 后在网络设置中选择你的 WiFi 并输入密码即可。

---

## BAT 与维护

### Q17. BAT 提示无法获取 SSH 主机密钥指纹 / 连接失败？

- 确认电脑与 K40 在同一局域网，IP 正确且能 ping 通；
- 确认 Windows 10/11 自带 OpenSSH（`ssh-keyscan.exe`、`ssh-keygen.exe`），Path 中存在 `C:\Windows\System32\OpenSSH\`；
- 确认 K40 的 22 端口可达，且用户名/密码正确；
- 查看脚本输出的 `preflight.log` 与 `install.log`；
- 重新刷机后 SSH 主机密钥会重新生成，本脚本每次动态获取指纹，不需要手动清缓存；若用其他 SSH 客户端，请删除其旧 known_hosts 中对应记录。

### Q18. 旧版本脚本升级到新 BAT 有影响吗？

没有负面叠加影响。新 BAT 会先备份将被覆盖的文件到 `/var/backups/k40-allinone/<时间戳>/`，再覆盖安装并重启相关服务；已打补丁的 `resmon_service` 会检测并跳过；`k40-console-header`、`k40-appcenter-permfix` 等新服务会直接安装并设为开机自启。若担心，可先保留旧备份目录。

### Q19. 如何卸载补丁 / 恢复原始界面？

从 `/var/backups/k40-allinone/<时间戳>/` 按原路径复制回备份文件，然后重启对应服务或整机；或者重新刷入刷机包 rootfs（会清空系统分区内其他改动，但不会动 `fnos_vol`）。

### Q20. fnOS 首次启动提示激活/登录怎么办？

因为镜像已移除原设备授权文件并重置 machine-id，首次启动可能需要重新生成授权或按页面提示登录/激活。按 fnOS 页面指引操作即可；本地管理员账号仍为 `admin / admin1234567891011`。

---

## 新增补丁：控制台固定标题与应用中心权限修复

### Q21. 应用中心安装 DDNS-GO（或其他应用）提示 `permission denied` / “执行脚本出错且原因未知”怎么办？

**原因**：应用中心解压后的安装包目录（如 `/vol1/appcenter-downloads/DDNS-GO-6.18.3-tpk`）可能缺少执行位（变成 `644`），而包声明了 `run-as: package`，以应用用户执行 `cmd/install_init` 时无法进入目录，报：

```text
fork/exec /vol1/appcenter-downloads/DDNS-GO-6.18.3-tpk/cmd/install_init: permission denied
```

**处理**：

1. 运行最新 `K40-fnOS-allinone-fixes.bat`，安装 `k40-appcenter-permfix.service`；
2. 检查服务是否运行：
   ```bash
   systemctl status k40-appcenter-permfix.service
   journalctl -u k40-appcenter-permfix -n 50 --no-pager
   ```
3. 确认 `/vol1/appcenter-downloads` 存在且 store pool 挂载在 `/vol1`；
4. 重新在应用中心安装即可。该服务会修复所有 `*-tpk` 目录以及 DDNS-GO 的 `@appcenter/@appdata/@appmeta` 目录，安装完成后 DDNS-GO 默认监听 `9876` 端口。

如果日志里没有修复记录且仍报错，用 `ls -ld /vol1/appcenter-downloads /vol1/appcenter-downloads/*-tpk` 检查目录权限并查看应用中心日志；若存储池不在 `/vol1`，需要修改脚本中的路径。

### Q22. 手机屏幕被日志刷屏，看不到 fnOS logo 和登录 IP 怎么办？

运行最新 `K40-fnOS-allinone-fixes.bat`，安装 `k40-console-header.service`。它会在 tty1 顶部固定显示 fnOS logo、Hostname、登录 IP 和 Web UI 地址，系统日志只在下方的滚动区域输出。验证：

```bash
systemctl status k40-console-header.service
journalctl -u k40-console-header -n 50 --no-pager
```

如果仍被清屏，检查：

1. `/etc/systemd/system/getty@tty1.service.d/10-k40-header.conf` 是否存在；
2. `/etc/systemd/system/getty@tty1.service.d/override.conf` 中 agetty 是否带 `-i`；
3. fnOS 大版本升级后是否重新运行过 BAT。

### Q23. 控制台固定标题会占用很多资源或影响 SSH 吗？

不会影响 SSH 和 Web 管理。脚本仅循环读取 `/etc/issue`、检查 `/dev/vcsa1` 是否需要重绘，每 1.5 秒一次，开销很小；只有在 IP、终端尺寸变化或标题被破坏时才重绘。它只作用于本机 tty1 物理屏幕。

### Q24. 应用中心权限修复服务会修改我的文件内容或所有者吗？

不会。它只在目录或 `server/ddns-go-*` 文件缺少执行位时执行 `chmod` 补齐权限位；不改变所有者，不写文件内容，不修改 `/vol1` 用户数据。