# -*- coding: utf-8 -*-
# Redmi K40 (alioth) fnOS V3.2.0 installer - Option 1 (no partitioning / no formatting)
# Restores rootfs onto a pre-created ext4 partition PARTLABEL=fnos_root,
# writes generic fnOS boot image to chosen A/B slot, leaves fnos_vol untouched.
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Adb = Join-Path $Root 'tools\adb.exe'
$Busybox = Join-Path $Root 'tools\arm64\busybox'
$Precheck = Join-Path $Root 'tools\arm64\precheck.sh'
$RestoreSh = Join-Path $Root 'tools\arm64\restore_rootfs.sh'
$WriteBootSh = Join-Path $Root 'tools\arm64\write_boot.sh'
$RootfsArchive = Join-Path $Root 'payload\fnos-rootfs.tar.gz'
$BootImage = Join-Path $Root 'payload\boot-fnos-generic.img'
$BackupRoot = Join-Path $Root 'backup'

function Fail([string]$msg) {
    Write-Host ""
    Write-Host "错误：$msg" -ForegroundColor Red
    Write-Host "安装已终止；如尚未开始写入，手机不会被改动。"
    Read-Host "按回车退出"
    exit 1
}

function Invoke-Adb {
    param([string[]]$AdbArgs)
    $out = & $Adb -s $script:Serial @AdbArgs 2>&1
    $code = $LASTEXITCODE
    return @{ Code = $code; Out = ($out -join "`n") }
}

function Parse-KeyValues([string]$text) {
    $ht = @{}
    foreach ($line in ($text -split "`r?`n")) {
        if ($line -match '^([A-Z0-9_]+)=(.*)$') {
            $ht[$Matches[1]] = $Matches[2]
        }
    }
    return $ht
}

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " Redmi K40 (alioth) fnOS V3.2.0 完整刷机包（方案 1：不自动分区、不格式化）" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "本脚本只做三件事："
Write-Host "  1. 将 fnOS 系统 rootfs 恢复到预先存在的 fnos_root 分区（ext4）"
Write-Host "  2. 将通用内核/initramfs 启动镜像写入你选择的 A 或 B 槽 boot 分区"
Write-Host "  3. 不改动 fnos_vol 分区，不切割/格式化任何分区"
Write-Host ""
Write-Host "使用前提："
Write-Host "  * Redmi K40 / alioth，Bootloader 已解锁"
Write-Host "  * 已手动创建并格式化 fnos_root（ext4，建议 >= 24GiB）"
Write-Host "  * 已手动创建 fnos_vol（用于之后在飞牛里创建存储池；本包不改动它）"
Write-Host "  * 手机已进入 TWRP Recovery，USB 连接电脑并可用 adb"
Write-Host "  * 建议先备份手机中重要数据"
Write-Host ""
$pre = Read-Host "确认已满足以上前提并继续？输入 Y 继续，其他键退出"
if ($pre.Trim().ToUpper() -ne 'Y') { Fail "用户取消" }

foreach ($f in @($Adb, $Busybox, $Precheck, $RestoreSh, $WriteBootSh, $RootfsArchive, $BootImage)) {
    if (-not (Test-Path -LiteralPath $f)) { Fail "安装包文件缺失：$f" }
}

Write-Host "`n[0/7] 校验 payload 文件完整性（SHA256）..."
$checksumFile = Join-Path $Root 'payload\checksums.sha256'
if (Test-Path -LiteralPath $checksumFile) {
    foreach ($line in (Get-Content -LiteralPath $checksumFile)) {
        if ($line -match '^([0-9a-fA-F]{64})\s+(.+)$') {
            $expect = $Matches[1].ToLower()
            $name = $Matches[2].Trim()
            $file = Join-Path (Join-Path $Root 'payload') $name
            if (-not (Test-Path -LiteralPath $file)) { Fail "payload 缺少文件：$name" }
            Write-Host "  计算 $name 的 SHA256 ..." -NoNewline
            $actual = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLower()
            if ($actual -ne $expect) {
                Fail "payload 文件校验失败：$name`n期望：$expect`n实际：$actual`n安装包可能未完整解压或已损坏，请重新解压/下载。"
            }
            Write-Host " OK"
        }
    }
}
Write-Host "  payload 校验通过。"

Write-Host "`n[1/7] 检查 ADB 设备..."
& $Adb start-server *> $null
$devRaw = & $Adb devices 2>&1
$devices = @()
foreach ($line in $devRaw) {
    if ($line -match '^(\S+)\s+(device|recovery)\s*$') {
        $devices += $Matches[1]
    }
}
if ($devices.Count -eq 0) {
    Fail "未检测到 ADB 设备。请确认手机已进入 TWRP Recovery、USB 线已连接，并在设备管理器中能被识别。"
}
if ($devices.Count -gt 1) {
    Fail "检测到多个 ADB 设备，请只保留一台 K40 连接电脑后重试。"
}
$script:Serial = $devices[0]
Write-Host "  已连接设备：$($script:Serial)"

Write-Host "`n[2/7] 推送安装工具..."
$r = Invoke-Adb @('push', $Busybox, '/tmp/k40-busybox'); if ($r.Code -ne 0) { Fail "推送 busybox 失败：$($r.Out)" }
$r = Invoke-Adb @('push', $Precheck, '/tmp/k40-precheck.sh'); if ($r.Code -ne 0) { Fail "推送 precheck 失败：$($r.Out)" }
$r = Invoke-Adb @('push', $RestoreSh, '/tmp/k40-restore.sh'); if ($r.Code -ne 0) { Fail "推送 restore 脚本失败：$($r.Out)" }
$r = Invoke-Adb @('push', $WriteBootSh, '/tmp/k40-write-boot.sh'); if ($r.Code -ne 0) { Fail "推送 write_boot 脚本失败：$($r.Out)" }
$r = Invoke-Adb @('shell', 'chmod 755 /tmp/k40-busybox /tmp/k40-precheck.sh /tmp/k40-restore.sh /tmp/k40-write-boot.sh')
if ($r.Code -ne 0) { Fail "设置工具权限失败：$($r.Out)" }

Write-Host "`n[3/7] 读取设备与分区信息..."
$r = Invoke-Adb @('shell', 'sh /tmp/k40-precheck.sh')
$pc = Parse-KeyValues $r.Out
if (-not $pc.ContainsKey('PRECHECK_DONE')) {
    Fail "分区预检查失败：`n$($r.Out)"
}
$modelText = "$($pc['DEVICE']) $($pc['DEVICE_VENDOR']) $($pc['BUILD_PRODUCT'])"
if ($modelText -notmatch 'alioth') {
    Fail "当前设备不是 Redmi K40 / alioth（识别到：$modelText）。本包仅适用于 K40 alioth。"
}
if ($pc['UID'] -ne '0') { Fail "TWRP 中没有 root 权限（uid=$($pc['UID'])），无法恢复分区。" }

$rootDev = $pc['ROOTDEV']; $volDev = $pc['VOLDEV']; $bootA = $pc['BOOT_A']; $bootB = $pc['BOOT_B']
if (-not $rootDev) { Fail "未找到 PARTLABEL=fnos_root 的 fnos_root 分区。请先手动创建并格式化 fnos_root（ext4）。" }
if (-not $volDev) { Fail "未找到 PARTLABEL=fnos_vol 的 fnos_vol 分区。请先手动创建 fnos_vol 分区。" }
if (-not $bootA -or -not $bootB) { Fail "未找到 boot_a / boot_b 分区（TWRP 的 by-name 未识别）。" }
$rootBlk = $pc['ROOT_BLK']; $volBlk = $pc['VOL_BLK']
if ($rootBlk -notmatch 'TYPE="ext4"') {
    Fail "fnos_root ($rootDev) 当前不是 ext4 文件系统（blkid: $rootBlk）。本脚本不会格式化，请先在 TWRP 中手动把它格式化为 ext4 并保留 PARTLABEL=fnos_root。"
}
$rootGib = 0.0; $volGib = 0.0
if ($pc['ROOT_SECTORS']) { $rootGib = [math]::Round(([double]$pc['ROOT_SECTORS'] * 512) / 1GB, 2) }
if ($pc['VOL_SECTORS'])  { $volGib  = [math]::Round(([double]$pc['VOL_SECTORS']  * 512) / 1GB, 2) }
if ($rootGib -lt 12.0) {
    Fail ("fnos_root 容量仅 {0} GiB，不足以容纳当前 fnOS 系统（约 9.3GB 文件，建议 >= 24 GiB）。请扩容 fnos_root 后重试。" -f $rootGib)
}
if ($rootGib -lt 24.0) {
    Write-Host ("  警告：fnos_root 为 {0} GiB，可安装但空间偏紧；建议 >= 24 GiB。" -f $rootGib) -ForegroundColor Yellow
}
Write-Host "  设备型号：$modelText"
Write-Host "  当前活动槽：$($pc['SLOT_SUFFIX'])"
Write-Host "  fnos_root：$rootDev  ($rootGib GiB, $rootBlk)"
Write-Host "  fnos_vol ：$volDev  ($volGib GiB, $volBlk)"
Write-Host "  boot_a   ：$bootA"
Write-Host "  boot_b   ：$bootB"
if ($volBlk -and $volBlk.Trim().Length -gt 0) {
    Write-Host ""
    Write-Host "  注意：fnos_vol 当前已有文件系统/签名：$volBlk" -ForegroundColor Yellow
    Write-Host "  本安装包不会修改或格式化 fnos_vol；如果要全新创建存储池，请自行提前处理。" -ForegroundColor Yellow
    $vans = Read-Host "继续安装（不会动 fnos_vol）？输入 Y 继续，其他键退出"
    if ($vans.Trim().ToUpper() -ne 'Y') { Fail "用户取消" }
}

Write-Host "`n[4/7] 选择目标槽位（需二次确认）..."
$slot = ''
while ($slot -ne 'A' -and $slot -ne 'B') {
    $slot = (Read-Host "请选择要刷入的槽位：输入 A 或 B").Trim().ToUpper()
}
if ($slot -eq 'A') { $bootDev = $bootA; $bootPart = 'boot_a' } else { $bootDev = $bootB; $bootPart = 'boot_b' }
Write-Host ""
Write-Host "  即将执行以下写入：" -ForegroundColor Cyan
Write-Host "    * 恢复 fnos_root：$rootDev（清空该分区旧内容后解压新系统）"
Write-Host "    * 写入 $bootPart：$bootDev <- boot-fnos-generic.img"
Write-Host "    * 不改动 fnos_vol：$volDev"
Write-Host "    * 不改动另一个 boot 槽位"
Write-Host ""
$slot2 = (Read-Host "二次确认：请再次输入目标槽位（$slot）").Trim().ToUpper()
if ($slot2 -ne $slot) { Fail "槽位二次确认不一致（第一次 $slot，第二次 $slot2），已取消，未写入任何数据。" }
Write-Host "  槽位已二次确认：$slot" -ForegroundColor Green
$final = Read-Host "最后确认：将覆盖 $bootPart 和 fnos_root 内容，输入 YES 开始写入"
if ($final -cne 'YES') { Fail "用户未确认 YES，已取消。" }

Write-Host "`n[5/7] 备份原 boot_$slot 分区..."
$ts = Get-Date -Format 'yyyyMMdd-HHmmss'
$bdir = Join-Path $BackupRoot $ts
New-Item -ItemType Directory -Force -Path $bdir | Out-Null
$bootBackupLocal = Join-Path $bdir ("boot_{0}.before.img" -f $slot)
$r = Invoke-Adb @('shell', "/tmp/k40-busybox dd if=$bootDev of=/tmp/k40-boot-backup.img bs=1M conv=fsync")
if ($r.Code -ne 0) { Fail "备份 boot_$slot 失败：$($r.Out)" }
$r = Invoke-Adb @('pull', '/tmp/k40-boot-backup.img', $bootBackupLocal)
if ($r.Code -ne 0 -or -not (Test-Path -LiteralPath $bootBackupLocal) -or ((Get-Item -LiteralPath $bootBackupLocal).Length -lt 1MB)) {
    Fail "拉取 boot_$slot 备份失败，已停止，未写入 boot。"
}
Invoke-Adb @('shell', 'rm -f /tmp/k40-boot-backup.img') | Out-Null
# 额外保存分区表文本与 GPT 头（只读备份，失败不阻断）
try {
    $pinv = Invoke-Adb @('shell', 'ls -l /dev/block/by-name 2>/dev/null; echo ---; cat /proc/partitions 2>/dev/null')
    Set-Content -LiteralPath (Join-Path $bdir 'partitions.txt') -Value $pinv.Out -Encoding UTF8
    $g = Invoke-Adb @('shell', '/tmp/k40-busybox dd if=/dev/block/sda of=/tmp/k40-gpt-head.bin bs=4096 count=64 2>/dev/null')
    if ($g.Code -eq 0) {
        Invoke-Adb @('pull', '/tmp/k40-gpt-head.bin', (Join-Path $bdir 'sda-gpt-head.bin')) | Out-Null
        Invoke-Adb @('shell', 'rm -f /tmp/k40-gpt-head.bin') | Out-Null
    }
} catch {}
Write-Host "  备份已保存：$bdir"

Write-Host "`n[6/7] 恢复 fnOS rootfs（约 3.6GB，通过 USB 流式传输，请勿断开数据线）..."
Write-Host "  先推送启动镜像到手机 /tmp ..."
$r = Invoke-Adb @('push', $BootImage, '/tmp/k40-boot-fnos.img')
if ($r.Code -ne 0) { Fail "推送 boot 镜像失败：$($r.Out)" }

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $Adb
$psi.Arguments = "-s $($script:Serial) shell -T `"sh /tmp/k40-restore.sh $rootDev`""
$psi.UseShellExecute = $false
$psi.RedirectStandardInput = $true
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.CreateNoWindow = $true
$proc = New-Object System.Diagnostics.Process
$proc.StartInfo = $psi
[void]$proc.Start()
$outTask = $proc.StandardOutput.ReadToEndAsync()
$errTask = $proc.StandardError.ReadToEndAsync()
$fs = [System.IO.File]::OpenRead($RootfsArchive)
$total = $fs.Length
$buf = New-Object byte[] (4MB)
$sent = 0
$lastTime = Get-Date
$streamOk = $true
try {
    while (($n = $fs.Read($buf, 0, $buf.Length)) -gt 0) {
        $proc.StandardInput.BaseStream.Write($buf, 0, $n)
        $sent += $n
        if (((Get-Date) - $lastTime).TotalSeconds -ge 1) {
            $pct = [math]::Round(($sent / $total) * 100, 1)
            Write-Host ("`r  传输进度：{0}%  ({1:N1}/{2:N1} MiB)" -f $pct, ($sent/1MB), ($total/1MB)) -NoNewline
            $lastTime = Get-Date
        }
    }
    $proc.StandardInput.BaseStream.Flush()
} catch {
    $streamOk = $false
    $streamErr = $_.Exception.Message
} finally {
    $fs.Close()
    try { $proc.StandardInput.Close() } catch {}
}
Write-Host ""
$proc.WaitForExit()
$scriptOut = $outTask.Result
$scriptErr = $errTask.Result
if ($scriptOut) { Write-Host $scriptOut }
if ($scriptErr) { Write-Host $scriptErr -ForegroundColor DarkYellow }
if (-not $streamOk) { Fail "向手机传输 rootfs 时出错：$streamErr（boot 尚未写入）" }
if ($proc.ExitCode -ne 0 -or $scriptOut -notmatch 'RESTORE_OK') {
    Fail "rootfs 恢复失败（exit=$($proc.ExitCode)）。boot_$slot 尚未写入，原 boot 保持不变。"
}
Write-Host "  rootfs 恢复完成。" -ForegroundColor Green

Write-Host "`n[7/7] 写入 $bootPart..."
$r = Invoke-Adb @('shell', "sh /tmp/k40-write-boot.sh $bootDev /tmp/k40-boot-fnos.img")
if ($r.Out) { Write-Host $r.Out }
if ($r.Code -ne 0 -or $r.Out -notmatch 'BOOT_OK') {
    Fail "写入 $bootPart 失败：$($r.Out)。rootfs 已恢复，但启动镜像未写入；可用备份 $bootBackupLocal 恢复原 boot。"
}
Invoke-Adb @('shell', 'rm -f /tmp/k40-boot-fnos.img /tmp/k40-restore.sh /tmp/k40-write-boot.sh /tmp/k40-precheck.sh /tmp/k40-busybox') | Out-Null
Write-Host "  启动镜像已写入 $bootPart。" -ForegroundColor Green

Write-Host ""
Write-Host "============================================================" -ForegroundColor Green
Write-Host " 飞牛系统安装完成！" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host "备份位置：$bdir"
Write-Host "  - 原启动镜像：$bootBackupLocal"
Write-Host ""
if ($slot -eq 'B') {
    Write-Host "启动方式（B 槽）：" -ForegroundColor Yellow
    Write-Host "  关机后，长按【音量上 + 电源键】按 Recovery 路径启动 B 槽 fnOS；"
    Write-Host "  已知 K40 直接正常开机可能停在 fastboot 或进入 Android，这是 B 槽启动路径限制。"
} else {
    Write-Host "启动方式（A 槽）：" -ForegroundColor Yellow
    Write-Host "  正常开机应从 A 槽启动 fnOS；若仍进入 Android，请确认切槽方式。"
}
Write-Host ""
Write-Host "首次启动需要约 30 秒到系统；进入后请在浏览器访问 http://<手机IP>:5666 或 :5667。"
Write-Host "默认登录账号：admin，默认密码：admin1234567891011（首次登录后请立即修改）。"
Write-Host "  已在安装包内内置全部修复（#16 内核与 Issue #5 写回修复、OTG、四路摄像头、GPS、NFC、电话/短信、通话音频、传感器/自动亮度/旋转、Venus 硬件转码、NPU、GPU 监控、桌面/终端、Wi-Fi/移动网络、兼容转码、输入法、四网 APN、zram、相册权限守护等），无需再运行 BAT。"
Write-Host "进入飞牛后，在【存储空间】里使用 fnos_vol 分区创建存储池即可；本安装包没有预先格式化它。"
Write-Host "如果启动异常，可用 TWRP 把备份的 boot_$slot.before.img 写回 $bootDev。"
Write-Host ""
Read-Host "按回车退出"