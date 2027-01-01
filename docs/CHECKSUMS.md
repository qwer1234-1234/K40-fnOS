# 校验值

发布附件均为本仓库构建产物。下载后请核对 SHA256；合并后的 ZIP 与整体 ZIP 的 SHA256 一致。

## V3.2.0（最新版本）

| 文件 | 大小（bytes） | SHA256 |
|---|---:|---|
| `K40-fnOS-V3.2.0-flashpkg.zip.001` | 1,992,294,400 | `48e20b5178a5dc76e473d03489f50b754188f37f4a2573b0001d3e94eecbbfe1` |
| `K40-fnOS-V3.2.0-flashpkg.zip.002` | 1,652,033,611 | `4f195a2dd291435b70c595826f74358276815a297ccd08233376bc8f0e125634` |
| 合并后 `K40-fnOS-V3.2.0-flashpkg.zip` | 3,644,328,011 | `0544c3f25ecc3c465954b745fa700ee90870c80f1bda078ac14423392e7af904` |
| `K40-fnOS-V3.2.0-kernel-source-7.2.2-alioth-16.tar.gz` | 273,084,809 | `0b0bc0d837b9cbe1dbef6fd05e1d5fe1f6010676342543aec2be78c2c610d40a` |
| `payload/fnos-rootfs.tar.gz`（V3.2.0 包内） | 3,566,699,703 | `d9f4fe128e2f39c0d67c1ace8b53711514019d4e817315db57ec254765c0efb5` |
| `payload/boot-fnos-generic.img`（V3.2.0 包内，#16 内核） | 67,944,448 | `1f282da811e87971d3bf79db74710850903e46beb580c92d6507e700986a2462` |
| `payload/checksums.sha256`（V3.2.0 包内） | 173 | `4b3f3ad4b3c06234c77d9c40e36cbadcef7a3f65d8083169a7444c6315c3b86d` |
| `SHA256SUMS.txt` | 770 | `4a14f676b159656b1831afafaaba3b2859ae966b967fb4eb884c593cb6705f8d` |
| `刷机说明.md`（最新修订版） | 12,187 | `1e84cba55d97ca73d813095d7de24486b4fd87e73e24ddbf59fc3c99cc7c07ba` |
| `V3.2.0-更新说明.md` | 13,401 | `5b08409b10d4e5a1e605c83cbfec2e38ba17184627c4971644e28816eb73b3bd` |
| `关键功能实现路径说明.md` | 54,497 | `190c3ad668fdcb449e58929da7df34f9381ba2138d9b94853bf457d6982797b1` |
| `V3.2.0-下载与合并说明.txt` | 2,199 | `2e829a278215e38a7b128b5e6215c038fd0881dfbd473d0b5ae7a704e01fedcc` |
| `K40-V3.2.0-USB驱动补全.bat`（Release 资产名 `K40-V3.2.0-USB-drivers-supplement.bat`） | 38,025,318 | `f9b99d4dc1f313ac477c548decd52727fb9fb05f764af1314edae42afda1001c` |

合并命令（Windows CMD）：

```bat
copy /b K40-fnOS-V3.2.0-flashpkg.zip.001 + K40-fnOS-V3.2.0-flashpkg.zip.002 K40-fnOS-V3.2.0-flashpkg.zip
```

V3.2.0 基于 2027-01-01 当前 K40 实机 fnOS 只读提取、在电脑副本清理个人数据后制作，内置到 Linux 7.2.2-alioth #16 的全部累计更新：内核 #16（Issue #5 写回修复）、OTG 切换、四路摄像头与桌面相机、电话/短信与双向通话/短信、呼叫音频与 IMSD、GPS 双通道定位、NFC、传感器、Venus 转码加固、NPU 核验、nmbd 超时修复、第三方应用保留并清空数据等；刷机后无需运行 BAT（USB 驱动补全 BAT 为可选补充，仅用于额外补齐 USB 外设驱动）。详见 [V3.2.0 发布说明](V3.2.0-RELEASE.md)、[关键功能实现路径说明](V3.2.0-IMPLEMENTATION.md) 与 [V3.2.0 USB 驱动补全说明](V3.2.0-USB-DRIVER-SUPPLEMENT.md)。

V3.2.0 Release 同时上传 **#16 内核源码包** `K40-fnOS-V3.2.0-kernel-source-7.2.2-alioth-16.tar.gz`，包含完整 Linux 7.2.2-alioth 源码、最终 `.config` 与 `config-7.2.2-alioth-16`（两者一致）、`README-内核源码说明.txt` 与 `K40-patches-v3/`（含 #16 Issue #5 写回修复与 OTG DTS 补丁）。WSL 静态验证 PASS=234 / FAIL=0 / WARN=1，发布目录 SHA256SUMS 7/7 校验通过。

## V3.1.0（历史版本）

| 文件 | 大小（bytes） | SHA256 |
|---|---:|---|
| `K40-fnOS-V3.1.0-flashpkg.zip.001` | 1,992,294,400 | `83f295ba997f2432d91fd07f761369d0c6bc35270bc1408a413ac0824954905f` |
| `K40-fnOS-V3.1.0-flashpkg.zip.002` | 841,530,481 | `be52505853b94133c2ed954573320ccc4049f358ad191d007835493c9feb31c7` |
| 合并后 `K40-fnOS-V3.1.0-flashpkg.zip` | 2,833,824,881 | `92b0fefbd47879ac20e27e2f1e594d010ac6b25095a5abaebba95b5004496460` |
| `K40-fnOS-V3.1.0-kernel-source-7.2.2-alioth-49.tar.gz` | 278,545,893 | `9fb41ba4e4f439176028fc5013e0b53d3692139e45fe78ea8ffdaa32ea8a1dd2` |
| `payload/fnos-rootfs.tar.gz`（V3.1.0 包内） | 2,817,567,866 | `92de63aa3a03388871334ca4ab7f30f58730ecf64231aa615f3af9734421e4ea` |
| `payload/boot-fnos-generic.img`（V3.1.0 包内，#49 内核） | 67,518,464 | `39373569d8d9eb2f142594b4266111c5b1964166dade9676e49f880c25bbdb23` |
| `payload/checksums.sha256`（V3.1.0 包内） | 173 | `bf9add2be08ac4886bbdddabd90c154894433c9aa74ff4be753928c913dab8bc` |
| `SHA256SUMS.txt` | 412 | `30c744f08ca2cc6c2a5cff16fdfdb730d9ef637ce93417566118c0b16954cb6a` |

合并命令（Windows CMD）：

```bat
copy /b K40-fnOS-V3.1.0-flashpkg.zip.001 + K40-fnOS-V3.1.0-flashpkg.zip.002 K40-fnOS-V3.1.0-flashpkg.zip
```

V3.1.0 基于 2026-12-30 当前 K40 实机 fnOS 重新只读提取、在电脑副本清理个人数据后制作，内置到 Linux 7.2.2-alioth #49 的全部累计更新：内核 #49（GPIO 代理内建、修复 Arch Linux 声卡丢失）、系统状态 Wi-Fi/移动网络、控制中心长按 1.2 秒跳转、CPU/GPU 状态统一、截屏/录屏悬浮条、音频 +6dB、本地兼容转码与相册/影视/飞牛 fnOS 播放修复、全应用输入法修复、10W 充电修复、温控权重与阈值调整、转码缓存 7 天定时清理等；刷机后无需运行 BAT。详见 [V3.1.0 发布说明](V3.1.0-RELEASE.md)。

V3.1.0 Release 同时上传 **#49 内核源码包** `K40-fnOS-V3.1.0-kernel-source-7.2.2-alioth-49.tar.gz`，包含完整 Linux 7.2.2-alioth 源码、最终 `.config` 与 `config-7.2.2-alioth-49`（两者一致）、`README-内核源码说明.txt` 与 `K40-patches-v3/` 9 个补丁/配套归档。WSL 阶段 1/2/3 验证全部通过。

## V3.0.0（历史版本）

| 文件 | 大小（bytes） | SHA256 |
|---|---:|---|
| `K40-fnOS-V3.0.0-flashpkg.zip.001` | 1,992,294,400 | `472bed770aece590fd2f802b4f2430ee6d59445c26bc27233c9006fc628e142d` |
| `K40-fnOS-V3.0.0-flashpkg.zip.002` | 836,654,748 | `30643a09ddf56e46bf38cfccf1ee64008f97dd5a38e243eb5f5d1504b589470e` |
| 合并后 `K40-fnOS-V3.0.0-flashpkg.zip` | 2,828,949,148 | `733f1fef758df24214ccd65176521a0e5ec64260e512cc905a83e3a93ed79db6` |
| `K40-fnOS-V3.0.0-kernel-source-7.2.2-alioth-48.tar.gz` | 273,166,002 | `aaa0100f296c59bff5a507e871eb1f9646d29b38772b596cbfebb2a89c1f7f50` |
| `payload/fnos-rootfs.tar.gz`（V3.0.0 包内） | 2,812,516,813 | `ff317c27dbde73d33386b0863555c186c10ed1efc0299e62e16e76091fdc747f` |
| `payload/boot-fnos-generic.img`（V3.0.0 包内，#48 内核） | 67,588,096 | `a8ab119590f2877558953beff57b534e1073fad0a995f9aaa74dca48b34256ae` |
| `payload/checksums.sha256`（V3.0.0 包内） | 174 | `eab40b46431243e2c05f2509a851b2b17d70715873563b081371ca9116dac6db` |
| `SHA256SUMS.txt` | 412 | `9c95b8d95fd678ee0ec1dde7c33871e38b7a061dc915130bf730e438f11efa57` |

合并命令（Windows CMD）：

```bat
copy /b K40-fnOS-V3.0.0-flashpkg.zip.001 + K40-fnOS-V3.0.0-flashpkg.zip.002 K40-fnOS-V3.0.0-flashpkg.zip
```

V3.0.0 基于 2026-12-28 当前 K40 实机 fnOS 重新只读提取、在电脑副本清理个人数据后制作，内置到 Linux 7.2.2-alioth #48 的全部累计更新：内核 #46/#47/#48、FT8756 触摸修复、桌面 GPU 硬件渲染与 90/120Hz、桌面应用与交互完善、性能/监控优化等；刷机后无需运行 BAT。详见 [V3.0.0 发布说明](V3.0.0-RELEASE.md)。

V3.0.0 Release 同时上传 **#48 内核源码包** `K40-fnOS-V3.0.0-kernel-source-7.2.2-alioth-48.tar.gz`，包含完整 Linux 7.2.2-alioth 源码、最终 `.config`、`config-7.2.2-alioth-48`、`README-内核源码说明.txt` 与 `K40-patches-v3/` 7 个补丁。

## V2.3.2（旧版，Release / tag / 附件原样保留）

| 文件 | 大小（bytes） | SHA256 |
|---|---:|---|
| `K40-fnOS-V2.3.2-flashpkg.zip.001` | 1,992,294,400 | `7d94ab141e2408233d53a4f6cb9292b095e40cbafa509aed398ca9bc6f2617e9` |
| `K40-fnOS-V2.3.2-flashpkg.zip.002` | 900,185,085 | `1d4f438319fcc0440df245089fde7e3511a5c6d172a5e20f2ce87f84929cac65` |
| 合并后 `K40-fnOS-V2.3.2-flashpkg.zip` | 2,892,479,485 | `0d07cb6f7557a68e4447301d3a86475072740c85d0b1091c6aa4f12f76a0c52b` |
| `payload/fnos-rootfs.tar.gz`（V2.3.2 包内） | 2,815,176,455 | `563dbc8079b4006e9166db933debaf791af022396a42546c07d78f7dd84fef44` |
| `payload/boot-fnos-generic.img`（V2.3.2 包内，#44 内核） | 67,649,536 | `feee0cb9fef6300fb47a8ce7bfeab28e278809ff9a41a944a73befcd42e2cca4` |
| `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip`（可选补丁） | 178,479 | `cbd7018984643569907ad18987964a279ff0d2c8564e9c28c91193efd0a48abf` |
| `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip.sha256`（可选补丁校验文件） | 106 | `57e3295ac86391d0b28baaeb3b05fa56bbb46f8962c0696646094ead475006cb` |

合并命令（Windows CMD）：

```bat
copy /b K40-fnOS-V2.3.2-flashpkg.zip.001 + K40-fnOS-V2.3.2-flashpkg.zip.002 K40-fnOS-V2.3.2-flashpkg.zip
```

V2.3.2 基于当前 K40 实机 fnOS 重新打包并彻底清除个人数据，内置 V2.2.0 全部能力，并新增 K40 触屏桌面与音量键启动门控、Linux 7.2.2-alioth #44（PM8150B FCC 用户上限修复）、NUT 去抖/中值滤波、电源键 DRM DPMS 熄屏、控制面板 AI 加速/系统监控/定时任务/通知中心与操作令牌鉴权等；刷机后无需运行 BAT。详见 [V2.3.2 发布说明](V2.3.2-RELEASE.md)。

V2.3.2 Release 另含可选补丁 `K40-fnOS-V2.3.2-terminal-patch-v1.0.zip`（桌面终端 v1.0，不包含在刷机包内）：安装、校验与回滚见 [桌面终端补丁文档](PATCH-TERMINAL.md)。

## V2.2.0（旧版，Release / tag / 附件保持不变）

| 文件 | 大小（bytes） | SHA256 |
|---|---:|---|
| `K40-fnOS-V2.2.0-flashpkg.zip.001` | 1,992,294,400 | `2c83d05409774ffc8f78a16cb947d8fd795000140c4c38c14f50a3522f8dcb8d` |
| `K40-fnOS-V2.2.0-flashpkg.zip.002` | 898,290,510 | `dd62181fd2b9cb58933ca638f2aab04f3f1c774de8d49453a57b8e8af5a539ac` |
| 合并后 `K40-fnOS-V2.2.0-flashpkg.zip` | 2,890,584,910 | `54af8f0a16ea9e721192cf4f25e3aa139e5b6d7b7828dbaaeca03f333cbbe927` |
| `payload/fnos-rootfs.tar.gz`（V2.2.0 包内） | 2,813,349,865 | `04a361e0742c3f07fbc45fe275f8a9f0cc334b35e5c41f3e2ae1925e0eb8b88c` |
| `payload/boot-fnos-generic.img` | 67,584,000 | `705fda597e9abc85effc098e73844e71d3d2cfa71ed7bfed34f3926784aa8123` |

合并命令（Windows CMD）：

```bat
copy /b K40-fnOS-V2.2.0-flashpkg.zip.001 + K40-fnOS-V2.2.0-flashpkg.zip.002 K40-fnOS-V2.2.0-flashpkg.zip
```

V2.2.0 基于当前 K40 实机 fnOS 提取并彻底清除个人数据，内置 V2.1.0 全部修复与 QNN/AI 组件，并新增 K40 控制面板、NUT UPS、温控保护、USB/OTG 模式管理、自动 SMB、配置备份/恢复与升级守护。刷机后无需运行 BAT。详见 [V2.2.0 发布说明](V2.2.0-RELEASE.md)。

> 重新打包修订（2026-12-26，版本号保持 V2.2.0）：补回 QNN MobileNetV2 分类运行文件并修复 `k40-qnn-classify.service`；修复 `k40-backup` 在 `admin` 下的列表/权限提示。以上表校验值为准。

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