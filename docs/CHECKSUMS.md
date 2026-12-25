# 校验值

发布附件均为本仓库构建产物。下载后请核对 SHA256；合并后的 ZIP 与整体 ZIP 的 SHA256 一致。

## V2.1.0（最新版本）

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

## 刷机包内 payload

| 文件 | 大小（bytes） | SHA256 |
|---|---:|---|
| `payload/fnos-rootfs.tar.gz` | 2,212,155,475 | `5e0f5389961413f221de41486c94a4a45faa0de4a3b16f5e9da200f1480ba97d` |
| `payload/boot-fnos-generic.img` | 67,584,000 | `705fda597e9abc85effc098e73844e71d3d2cfa71ed7bfed34f3926784aa8123` |

刷机脚本会在写入前用包内 `payload/checksums.sha256` 自动核对这些两个文件；若不一致会中止，请重新下载并解压。