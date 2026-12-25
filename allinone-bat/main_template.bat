@echo off
setlocal EnableExtensions EnableDelayedExpansion
title K40 飞牛综合修复设置

echo ============================================================
echo   K40 飞牛 fnOS 综合修复设置
echo   适用：使用前面 K40 飞牛通用刷机包刷入的系统
echo   包含：电源键/自动熄屏、CPU/GPU/内存显示、进程/服务列表、UPS 电池策略与 USB 直供、右侧电量状态栏
echo         控制台固定 logo/IP 与滚动日志、应用中心/相册权限守护、FN Connect/基带自愈
echo         zram 压缩 swap、中国广电 46015/cbnet APN、Chromium 浏览器
echo ============================================================
echo.

:ask_ip
set "K40_IP="
set /p "K40_IP=请输入 K40 飞牛局域网 IP 地址: "
if not defined K40_IP goto ask_ip
echo(!K40_IP!| findstr /r /c:"^[0-9A-Za-z.-][0-9A-Za-z.-]*$" >nul
if errorlevel 1 (
    echo IP 地址格式不正确，请重新输入。
    goto ask_ip
)

:ask_user
set "USER_NAME="
set /p "USER_NAME=请输入飞牛登录用户名（直接回车默认 admin）: "
if not defined USER_NAME set "USER_NAME=admin"
echo(!USER_NAME!| findstr /r /c:"^[0-9A-Za-z._-][0-9A-Za-z._-]*$" >nul
if errorlevel 1 (
    echo 用户名格式不正确，请重新输入。
    goto ask_user
)

set "REMOTE_DIR=/tmp/k40-allinone-install"
set "WORK_DIR=%TEMP%\K40-fnos-allinone-%RANDOM%-%RANDOM%"
set "K40_SELF=%~f0"
set "K40_PW_FILE=%WORK_DIR%\pw.txt"
mkdir "%WORK_DIR%" >nul 2>&1
if not exist "%WORK_DIR%" (
    echo [错误] 无法创建临时目录：%WORK_DIR%
    pause
    exit /b 1
)

echo.
echo 正在准备连接组件...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:K40_SELF,[Text.Encoding]::UTF8); $s=$t.LastIndexOf(':::K40-BEGIN bootstrap.ps1'); $e=$t.LastIndexOf(':::K40-END bootstrap.ps1'); if($s -lt 0 -or $e -lt 0 -or $e -le $s){exit 1}; $s=$t.IndexOf([char]10,$s)+1; $b=$t.Substring($s,$e-$s).Trim(); [IO.File]::WriteAllBytes($env:WORK_DIR+'\bootstrap.ps1',[Convert]::FromBase64String($b))"
if errorlevel 1 goto extract_failed
powershell -NoProfile -ExecutionPolicy Bypass -File "%WORK_DIR%\bootstrap.ps1" -SelfPath "%K40_SELF%" -OutDir "%WORK_DIR%"
if errorlevel 1 goto extract_failed
if not exist "%WORK_DIR%\plink.exe" goto extract_failed

echo.
echo 正在获取 %K40_IP% 的 SSH 主机密钥指纹...
set "HOSTKEY_FILE=%WORK_DIR%\hostkey.txt"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { $lines = & ssh-keyscan -T 5 -t ed25519 $env:K40_IP 2>$null; if(-not $lines){exit 1}; $fp = ($lines | & ssh-keygen -lf - 2>$null | Select-Object -First 1); if(-not $fp){exit 1}; $p = $fp -split '\s+'; if($p.Count -lt 2 -or $p[1] -notlike 'SHA256:*'){exit 1}; [IO.File]::WriteAllText($env:HOSTKEY_FILE, $p[1], (New-Object Text.UTF8Encoding($false))) } catch { exit 1 }"
if errorlevel 1 goto hostkey_failed
set /p HOSTKEY=<"%HOSTKEY_FILE%"
if not defined HOSTKEY goto hostkey_failed
echo [OK] 主机密钥指纹：%HOSTKEY%

echo.
echo 正在连接 %USER_NAME%@%K40_IP% ...
powershell -NoProfile -ExecutionPolicy Bypass -File "%WORK_DIR%\prompt.ps1" -Prompt "请输入 %USER_NAME%@%K40_IP% 的 SSH 登录密码（输入时不显示）: " -OutFile "%K40_PW_FILE%"
if errorlevel 1 goto password_failed
if not exist "%K40_PW_FILE%" goto password_failed
for %%A in ("%K40_PW_FILE%") do if %%~zA LSS 2 goto password_failed

"%WORK_DIR%\plink.exe" -ssh -batch -hostkey "%HOSTKEY%" -pwfile "%K40_PW_FILE%" "%USER_NAME%@%K40_IP%" "echo K40_FNOS_CONNECT_OK" >"%WORK_DIR%\preflight.log" 2>&1
if errorlevel 1 goto connect_failed
echo [OK] SSH 登录成功。

echo.
echo 正在上传综合修复组件...
call :upload "k40-powerkey" "k40-powerkey"
if errorlevel 1 goto upload_failed
call :upload "k40-powerkey.service" "k40-powerkey.service"
if errorlevel 1 goto upload_failed
call :upload "99-k40-powerkey.conf" "99-k40-powerkey.conf"
if errorlevel 1 goto upload_failed
call :upload "server.py" "server.py"
if errorlevel 1 goto upload_failed
call :upload "k40-ups-policy" "k40-ups-policy"
if errorlevel 1 goto upload_failed
call :upload "k40-ups-policy.service" "k40-ups-policy.service"
if errorlevel 1 goto upload_failed
call :upload "Setting-k40hw.js" "Setting-k40hw.js"
if errorlevel 1 goto upload_failed
call :upload "index-D1auxRov.js" "index-D1auxRov.js"
if errorlevel 1 goto upload_failed
call :upload "k40-console-header" "k40-console-header"
if errorlevel 1 goto upload_failed
call :upload "k40-console-header.service" "k40-console-header.service"
if errorlevel 1 goto upload_failed
call :upload "10-k40-header.conf" "10-k40-header.conf"
if errorlevel 1 goto upload_failed
call :upload "k40-appcenter-permfix" "k40-appcenter-permfix"
if errorlevel 1 goto upload_failed
call :upload "k40-appcenter-permfix.service" "k40-appcenter-permfix.service"
if errorlevel 1 goto upload_failed
call :upload "k40-zram-init.sh" "k40-zram-init.sh"
if errorlevel 1 goto upload_failed
call :upload "k40-zram.service" "k40-zram.service"
if errorlevel 1 goto upload_failed
call :upload "k40-apn-setup.sh" "k40-apn-setup.sh"
if errorlevel 1 goto upload_failed
call :upload "k40-data" "k40-data"
if errorlevel 1 goto upload_failed
call :upload "k40-cell-watch" "k40-cell-watch"
if errorlevel 1 goto upload_failed
call :upload "20-k40-shared-tmp.conf" "20-k40-shared-tmp.conf"
if errorlevel 1 goto upload_failed
call :upload "k40-fn-identity-fix.py" "k40-fn-identity-fix.py"
if errorlevel 1 goto upload_failed
call :upload "10-k40-fast-recover.conf" "10-k40-fast-recover.conf"
if errorlevel 1 goto upload_failed
call :upload "k40-allinone-install.sh" "k40-allinone-install.sh"
if errorlevel 1 goto upload_failed
echo [OK] 组件上传完成。

echo.
echo 正在通过 sudo 自动提权并安装全部修复...
type "%K40_PW_FILE%" | "%WORK_DIR%\plink.exe" -ssh -batch -hostkey "%HOSTKEY%" -pwfile "%K40_PW_FILE%" "%USER_NAME%@%K40_IP%" "sudo -S -p '' bash %REMOTE_DIR%/k40-allinone-install.sh" >"%WORK_DIR%\install.log" 2>&1
set "INSTALL_RC=!ERRORLEVEL!"
if exist "%WORK_DIR%\install.log" type "%WORK_DIR%\install.log"
if not "!INSTALL_RC!"=="0" goto install_failed

echo.
echo ============================================================
echo   全部安装完成
echo   1. 电源键：单击切换亮屏/熄屏，长按 3 秒关机，亮屏 5 分钟自动熄屏
echo   2. 设备信息：CPU/GPU 型号、架构与核心数、内存规格与频率正常显示
echo   3. 资源管理：进程与服务列表正常显示
echo   4. UPS：充电上下限；可选 USB 直供（达到充电上限后保持电池几乎不充不放）；低电量百分比触发通知，2 分钟后自动关机；右侧状态栏显示电量/UPS规则/供电
echo   5. 控制台固定显示：顶部始终保留 fnOS logo/登录 IP/Web UI，系统日志只在下方滚动
echo   6. 应用中心/相册权限修复：自动修复 *-tpk 安装包、DDNS-GO、/vol1/@appshare 与相册 appmeta postgres ACL，避免安装报 permission denied / 执行脚本出错
echo   7. FN Connect 修复：nginx PrivateTmp=false 解决 Ngx 100000101；同步修复唯一 device_id/machine_id，避免重复设备导致账号解绑/401
echo   8. 基带自愈：5G 注册卡死时 30 秒内强制回落 LTE 并恢复联网，减少 FN 远程断线时间
echo   9. 广电 APN：新增 Broadnet（46015/cbnet），移动/联通/电信/广电四网自动识别
echo   10. zram：启用 /dev/zram0 zstd 压缩 swap（内存 50%，上限 4 GiB）
echo   11. Chromium：自动预装浏览器；证书签发默认 Let's Encrypt 正式环境
echo   12. 旧文件已自动备份，相关服务已设置为开机自启
echo   注意：若后续升级 fnOS 大版本，重新运行本 BAT 即可恢复补丁
echo ============================================================
goto cleanup_ok

:extract_failed
echo [错误] 安装组件释放失败，请确认 BAT 文件完整未被修改。
goto cleanup_fail

:hostkey_failed
echo.
echo [错误] 无法获取飞牛的 SSH 主机密钥指纹。
echo   1. 请确认 IP 是 K40 飞牛的局域网地址并且 22 端口可达
echo   2. 请确认 Windows 已安装 OpenSSH 客户端（ssh-keyscan / ssh-keygen）
goto cleanup_fail

:password_failed
echo [错误] 未获取到登录密码。
goto cleanup_fail

:connect_failed
echo.
echo [错误] 无法登录飞牛，请检查以下项目：
echo   1. 输入的 IP 是否与飞牛在同一局域网且可以 ping 通
echo   2. 用户名和密码是否正确
echo   3. 该设备是否使用前面提供的 K40 飞牛通用刷机包刷入
echo.
echo 连接返回信息：
type "%WORK_DIR%\preflight.log"
goto cleanup_fail

:upload_failed
echo.
echo [错误] 上传组件失败，请检查网络后重试。
if exist "%WORK_DIR%\upload.log" type "%WORK_DIR%\upload.log"
goto cleanup_fail

:install_failed
echo.
echo [错误] 远程安装失败，请查看上面的日志。
goto cleanup_fail

:upload
type "%WORK_DIR%\%~1" | "%WORK_DIR%\plink.exe" -ssh -batch -hostkey "%HOSTKEY%" -pwfile "%K40_PW_FILE%" "%USER_NAME%@%K40_IP%" "mkdir -p %REMOTE_DIR% && cat > %REMOTE_DIR%/%2" >>"%WORK_DIR%\upload.log" 2>&1
if errorlevel 1 exit /b 1
exit /b 0

:cleanup_ok
if exist "%K40_PW_FILE%" del /f /q "%K40_PW_FILE%" >nul 2>&1
if exist "%WORK_DIR%" rmdir /s /q "%WORK_DIR%" >nul 2>&1
echo.
pause
exit /b 0

:cleanup_fail
if exist "%K40_PW_FILE%" del /f /q "%K40_PW_FILE%" >nul 2>&1
if exist "%WORK_DIR%" rmdir /s /q "%WORK_DIR%" >nul 2>&1
echo.
pause
exit /b 1

exit /b 0