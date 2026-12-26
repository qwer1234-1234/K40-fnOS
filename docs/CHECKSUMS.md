# 校验值

发布附件均为本仓库构建产物。下载后请核对 SHA256；合并后的 ZIP 与整体 ZIP 的 SHA256 一致。

## V2.2.0（最新版本）

| 文件 | 大小（bytes） | SHA256 |
|---|---:|---|
| `K40-fnOS-V2.2.0-flashpkg.zip.001` | 1,992,294,400 | `c28cfcb5a89aaa6cfac9e2dd29ec8ec59360917c4685a8bf99843295228d4712` |
| `K40-fnOS-V2.2.0-flashpkg.zip.002` | 895,453,695 | `ad093d379638947e96c337ff5b812b2bf912a7bfa0f1acb3a71c834c6a78e43a` |
| 合并后 `K40-fnOS-V2.2.0-flashpkg.zip` | 2,887,748,095 | `01aaed5e91700af7feec48056df88f016b283e9877c87e4f6f1b694d224ec68a` |
| `payload/fnos-rootfs.tar.gz`（V2.2.0 包内） | 2,810,513,846 | `6d5430c44bba494cc1438e2765babfd52a4d20f36deb70264d70dd9da0b86796` |
| `payload/boot-fnos-generic.img` | 67,584,000 | `705fda597e9abc85effc098e73844e71d3d2cfa71ed7bfed34f3926784aa8123` |

合并命令（Windows CMD）：

```bat
copy /b K40-fnOS-V2.2.0-flashpkg.zip.001 + K40-fnOS-V2.2.0-flashpkg.zip.002 K40-fnOS-V2.2.0-flashpkg.zip
```

V2.2.0 基于当前 K40 实机 fnOS 提取并彻底清除个人数据，内置 V2.1.0 全部修复与 QNN/AI 组件，并新增 K40 控制面板、NUT UPS、温控保护、USB/OTG 模式管理、自动 SMB、配置备份/恢复与升级守护。刷机后无需运行 BAT。详见 [V2.2.0 发布说明](V2.2.0-RELEASE.md)。

## V2.1.0（旧版，Release / tag / 附件保持不变）

| 文件 | 大小（bytes） | SHA256 |
|---|---:|---|
| `K40-fnOS-V2.1.0-flashpkg.zip.001` | 1,992,294,400 | `5dc02220b7b30f5cbbd770387a19e2609105a2caae55c3a4c9f09df519d7cfb4` |
| `K40-fnOS-V2.1.0-flashpkg.zip.002` | 1,325,379,257 | `d3d5a0b06cba447ba16cba25cfca512db6a4e1e6b4a339b0350a3d49c542374c` |
| 合并后 `K40-fnOS-V2.1.0-flashpkg.zip` | 3,317,673,657 | `b7775b16f561f823c5f25960bce1d9685a12804101b70e254913c69776ae2077` |
| `payload/fnos-rootfs.tar.gz`（V2.1.0 包内） | 3,301,103,908 | `c576c3369f31d7afaf1db6833228d7bbd79b053580d4b4ebc52d689e2bd36721` |
| `payload/boot-fnos-generic.img` | 67,584,000 | `705fda597e9abc85effc098e73844e71d3d2cfa71ed7bfed34f3926784aa8123` |

合并命令（Windows CMD）：

```bat
copy /b K40-fnOS-V2.1.0-flashpkg.zip.001 + K40-fnOS-V2.1.0-flashpkg.zip.002 K40-fnOS-V2.1.0-flashpkg.zip
```

V2.1.0 已内置全部修复与 QNN/AI 加速组件，刷机后无需运行 BAT。详见 [V2.1.0 发布说明](V2.1.0-RELEASE.md)。

## V1.0.0（旧版，附件保持不变）

| 文件 | 大小（bytes） | SHA256 |
|---|---:|---|
| `K40-fnOS-flashpkg.zip.001` | 1,992,294,400 | `10397c28ad113e963397c9b102817fa47f2d3c9266534480682d5e3c8cb7acbb` |
| `K40-fnOS-flashpkg.zip.002` | 297,089,712 | `7eb6f88099360cce12607a57a755509cdb925ed60760114e26fd445f9c03ba9a` |
| 合并后 `K40-fnOS-flashpkg.zip` | 2,289,384,112 | `eca1f7697e8dfd29bff32e8c988360ed921002073ecb6ed21196999030bbba14` |
| `K40-fnOS-allinone-fixes.bat` | 7,298,934 | `15137c10cdc7439e5b745ca812ba0b95cb2e4d9885bb97eda07f53195b607553` |

合并命令（Windows CMD）：

```bat
copy /b K40-fnOS-flashpkg.zip.001 + K40-fnOS-flashpkg.zip.002 K40-fnOS-flashpkg.zip
```

### V1.0.0 包内 payload

| 文件 | 大小（bytes） | SHA256 |
|---|---:|---|
| `payload/fnos-rootfs.tar.gz` | 2,212,155,475 | `5e0f5389961413f221de41486c94a4a45faa0de4a3b16f5e9da200f1480ba97d` |
| `payload/boot-fnos-generic.img` | 67,584,000 | `705fda597e9abc85effc098e73844e71d3d2cfa71ed7bfed34f3926784aa8123` |

刷机脚本会在写入前用包内 `payload/checksums.sha256` 自动核对这两个文件；若不一致会中止，请重新下载并解压。