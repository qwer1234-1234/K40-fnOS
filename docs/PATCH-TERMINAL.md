# K40 fnOS V2.3.2 可选补丁：桌面终端（v1.0）

本补丁为已运行 **K40 fnOS V2.3.2** 的 K40 手机增加“终端”应用。终端交互与界面参照小米 8 桌面终端实现，并适配 K40 触屏桌面、控制 API、虚拟键盘与剪贴板策略。

- **适用系统**：K40 fnOS V2.3.2（fnOS 1.2.1011 / Linux 7.2.2-alioth #44）
- **补丁版本**：v1.0（2026-12-27）
- **是否重刷**：否。不修改内核、boot、分区和个人数据
- **是否重启手机**：否。仅重启 K40 控制服务与桌面浏览器
- **回滚**：支持一键回滚到安装前状态
- **Release 页面**：<https://github.com/qwer1234-1234/K40-fnOS/releases/tag/v2.3.2>

> 本补丁是 V2.3.2 刷机包发布后追加的**可选增强补丁**，未包含在 V2.3.2 原始刷机包内。刷入 V2.3.2 后可按需安装；如后续重新刷机或 fnOS 大版本升级覆盖了桌面文件，请重新安装本补丁。

## 一、下载文件与校验

| 文件 | 大小（bytes） | SHA256 |
|---|---:|---|
| `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip` | 178,479 | `cbd7018984643569907ad18987964a279ff0d2c8564e9c28c91193efd0a48abf` |
| `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip.sha256` | 106 | 见 Release 附件 |

下载地址：

- `https://github.com/qwer1234-1234/K40-fnOS/releases/download/v2.3.2/K40-fnOS-V2.3.2-terminal-patch-v1.0.zip`
- `https://github.com/qwer1234-1234/K40-fnOS/releases/download/v2.3.2/K40-fnOS-V2.3.2-terminal-patch-v1.0.zip.sha256`

Windows 校验示例（CMD）：

```bat
certutil -hashfile K40-fnOS-V2.3.2-terminal-patch-v1.0.zip SHA256
```

## 二、补丁作用与新增功能

- **桌面入口**：在首页应用网格第二位与底部 Dock 新增“终端”图标，可随时打开；返回桌面或切换应用时保持当前终端会话，清除最近任务时关闭并清理会话。
- **本地 root PTY Bash**：提示符 `root@K40:/#`，支持命令历史（↑/↓）、Tab 补全、Ctrl+C、Ctrl+D、清屏、重启会话；输入 `exit` 退出后再次输入命令会自动新建会话。
- **多行代码运行**：“代码”面板可运行多行 Python 3 与 Bash 脚本，自动写入临时文件执行并在结束后清理。
- **复制与粘贴**：支持复制选中/全部终端输出、粘贴系统剪贴板；新增 Chromium 剪贴板策略与后端剪贴板兜底（支持 50,000+ 字节文本，nginx 请求体上限提升至 4 MB）。
- **虚拟键盘适配**：输入框获得焦点时终端区域整体上移，避免被 K40 虚拟键盘遮挡；虚拟键盘回车键直接提交；锁屏时自动收起键盘。
- **鉴权与网络**：复用 K40 现有 `/k40-mobile-api/`、`X-K40-Mobile` 与 `X-K40-Action-Token` 鉴权，不新增网络端口，不改变 fnOS 登录与防火墙策略。

## 三、修改文件

| 路径 | 作用 |
|---|---|
| `/usr/local/share/k40-desktop/index.html` | 引入 `terminal.css` / `terminal.js` |
| `/usr/local/share/k40-desktop/desktop.js` | 首页网格、Dock、原生应用生命周期、锁屏收起键盘 |
| `/usr/local/share/k40-desktop/terminal.js` | 新增终端前端 |
| `/usr/local/share/k40-desktop/terminal.css` | 新增终端样式与虚拟键盘避让 |
| `/usr/local/share/k40-mobile/server.py` | 新增 `/terminal-*` API 与 PTY 会话管理 |
| `/usr/local/share/k40-mobile/k40_mobile.conf` | `/k40-mobile-api/` 请求体上限提升到 4 MB |
| `/usr/trim/nginx/conf/conf.d/k40_mobile.conf` | 由 `ensure-nginx.sh` 同步生成 |
| `/etc/chromium/policies/managed/k40-clipboard.json` | 桌面 Chromium 剪贴板权限策略 |
| `/usr/local/share/k40-mobile/fnos-guard/snapshot.tar.gz` | 安装/回滚后刷新配置快照 |
| `/usr/local/sbin/k40-terminal-patch-rollback` | 本机回滚辅助脚本 |

安装前原始文件备份到 `/var/lib/k40/terminal-patch-backup/`。补丁不修改 `boot-mode`、UPS/温控/网络/SMB 配置、锁屏密码、浏览器数据或个人文件，也不触碰内部 `sda*` 分区。

## 四、安装方法

### 方式 A：Windows 一键安装（推荐）

1. 解压 `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip`。
2. 双击 `K40-Terminal-Patch-Windows.bat`。
3. 输入 K40 局域网 IP，SSH 用户名直接回车默认 `admin`。
4. 按提示依次输入：上传补丁的 SSH 密码（`scp`）、执行安装的 SSH 密码（`ssh`）、手机 `sudo` 密码。
5. 若首次连接提示确认主机指纹（`yes/no`），输入 `yes` 回车。
6. 等待出现“安装完成”。脚本会自动重启桌面浏览器；如停在锁屏界面，请正常解锁后打开“终端”。

> Windows 10/11 需启用系统自带“OpenSSH 客户端”（`scp` / `ssh`）。脚本使用 GBK 编码与 CRLF 换行，兼容中文 Windows CMD。

### 方式 B：Linux / macOS / WSL 手动安装

```bash
scp K40-fnOS-V2.3.2-terminal-patch-v1.0.zip admin@<K40_IP>:/tmp/
ssh -t admin@<K40_IP>
cd /tmp && unzip -o K40-fnOS-V2.3.2-terminal-patch-v1.0.zip
cd K40-fnOS-V2.3.2-terminal-patch-v1.0
sudo bash install.sh
```

也可只上传单文件自解压包：

```bash
scp K40-fnOS-V2.3.2-terminal-patch-v1.0/K40-fnOS-V2.3.2-terminal-patch-v1.0.run admin@<K40_IP>:/tmp/
ssh -t admin@<K40_IP> "sudo bash /tmp/K40-fnOS-V2.3.2-terminal-patch-v1.0.run"
```

### 只读检查与状态查询

安装前可先做只读检查（不修改任何文件）：

```bash
ssh -t admin@<K40_IP> "sudo bash /tmp/K40-fnOS-V2.3.2-terminal-patch-v1.0.run --check"
```

查看安装与备份状态：

```bash
ssh -t admin@<K40_IP> "sudo bash /tmp/K40-fnOS-V2.3.2-terminal-patch-v1.0.run --status"
```

正常输出应包含：`已检测到 K40 fnOS V2.3.2 桌面组件`、`补丁文件完整性与 Python 语法校验通过`。安装后状态显示“安装状态：已安装”“备份状态：可回滚”。

## 五、安装后验证

1. 解锁桌面，在首页应用网格或底部 Dock 点击“终端”。
2. 顶部状态显示 `已连接 · root@K40`，提示符为 `root@K40:/#`。
3. 输入 `uname -a` 回车，应返回 `7.2.2-alioth #44`。
4. 点击“代码”，选择 Python，输入 `print("hello K40")` 并运行，应输出 `hello K40`。
5. 点击输入框确认虚拟键盘弹出时输入栏上移且不被遮挡；按虚拟键盘回车可提交命令。
6. 返回桌面再重新进入终端，当前会话应保持；清除最近任务后重新打开会新建会话。

## 六、回滚方法

任选其一：

- **Windows 一键回滚**：双击 `K40-Terminal-Patch-Rollback-Windows.bat`，按提示输入 IP、用户名与密码。
- **手机本机执行**：
  ```bash
  ssh -t admin@<K40_IP> "sudo /usr/local/sbin/k40-terminal-patch-rollback"
  ```
- **使用 `.run` 文件**：
  ```bash
  ssh -t admin@<K40_IP> "sudo bash /tmp/K40-fnOS-V2.3.2-terminal-patch-v1.0.run --rollback"
  ```

回滚会恢复安装前的桌面、控制服务、nginx 配置与守卫快照，删除新增的终端文件与剪贴板策略，并重启相同服务，无需重启手机。回滚完成后桌面“终端”入口消失。

若确认不再需要备份与回滚命令，可手动清理：

```bash
ssh -t admin@<K40_IP> "sudo rm -rf /var/lib/k40/terminal-patch-backup /usr/local/sbin/k40-terminal-patch-rollback"
```

## 七、注意事项与限制

- 终端为**行式 PTY 终端**（与小米 8 参考实现一致），面向 `bash`、`python3` 与系统维护命令；`vim`、`htop` 等全屏 curses 程序未做专门渲染适配。
- 终端 shell 以 `root` 身份运行，请妥善保管 SSH 与 fnOS 登录凭据，不要把 K40 Web 界面暴露到不可信网络。
- 补丁安装/回滚仅重启 `k40-mobile-web.service` 与 `k40-desktop-browser.service`，不会重启手机，也不会修改 UPS、温控、SMB、存储或启动模式设置。
- 若重新刷入 V2.3.2 或未来 fnOS 升级覆盖 `/usr/local/share/k40-desktop/` 下文件，请重新安装本补丁。
- 通过局域网访问 `/k40-mobile-api/` 仍需要有效的 fnOS 登录态；这是原有安全策略，不是补丁问题。

## 八、实机验证记录（2026-12-27）

在 K40（192.168.5.33，fnOS 1.2.1011 / Linux 7.2.2-alioth #44）完成以下闭环验证：

1. 恢复到未打补丁的 V2.3.2 原始状态后，`--check` 通过，`--status` 显示未安装；
2. 使用自解压 `.run` 安装成功，文件 SHA256 与 `payload/SHA256SUMS.txt` 全部一致，`k40-mobile-web`、`k40-desktop-browser`、`trim_nginx`、`k40-desktop`、`k40-fnos-guard.timer` 均为 `active`；
3. 终端 API 回归通过：鉴权校验（无令牌返回 403）、初始提示符 `root@K40`、命令执行、窗口调整、Python/Bash 代码运行、剪贴板普通文本与 50,009 字节文本、退出与关闭清理、无 `/tmp/k40-term-*` 残留；
4. 使用 `.run --rollback` 回滚成功：原始文件哈希全部恢复，`terminal.js`/`terminal.css`/剪贴板策略移除，`/terminal-start` 返回 404，备份目录标记 `.rolled_back`；
5. 再次安装恢复最终状态并通过全部 API 回归，`k40-fnos-guard check` 返回 `ok: true`、`issues: []`。