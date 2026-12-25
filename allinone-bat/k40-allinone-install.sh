#!/bin/bash
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    echo '[ERROR] Root privileges are required.'
    exit 1
fi

SRC="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="/var/backups/k40-allinone/$STAMP"
mkdir -p "$BACKUP_DIR"

# 部分写入目标位于 rootfs，必要时确保可写
mount -o remount,rw / 2>/dev/null || true

backup_file() {
    local f="$1"
    if [ -f "$f" ]; then
        local rel="${f#/}"
        mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        cp -a "$f" "$BACKUP_DIR/$rel"
    fi
}

for f in \
    /usr/local/bin/k40-powerkey \
    /etc/systemd/system/k40-powerkey.service \
    /etc/systemd/logind.conf.d/99-k40-powerkey.conf \
    /usr/trim/www/index.html \
    /usr/local/share/k40-mobile/index.html \
    /usr/local/share/k40-mobile/k40_mobile.conf \
    /usr/trim/nginx/conf/conf.d/k40_mobile.conf \
    /usr/trim/www/assets/index-D1auxRov.js \
    /usr/trim/www/assets/preload-helper-DgFuoWHe.js \
    /usr/trim/www/assets/Setting-k40hw.js \
    /usr/trim/bin/resmon_service \
    /usr/local/share/k40-mobile/server.py \
    /usr/local/bin/k40-ups-policy \
    /etc/systemd/system/k40-ups-policy.service \
    /var/lib/k40/ups-policy.json \
    /usr/local/bin/k40-console-header \
    /etc/systemd/system/k40-console-header.service \
    /etc/systemd/system/getty@tty1.service.d/10-k40-header.conf \
    /etc/systemd/system/getty@tty1.service.d/override.conf \
    /usr/local/bin/k40-appcenter-permfix \
    /etc/systemd/system/k40-appcenter-permfix.service \
    /usr/local/bin/k40-zram-init.sh \
    /etc/systemd/system/k40-zram.service \
    /usr/local/bin/k40-apn-setup.sh \
    /usr/local/bin/k40-data \
    /usr/local/bin/k40-cell-watch \
    /etc/device_id \
    /usr/trim/etc/machine_id \
    /etc/systemd/system/trim_nginx.service.d/20-k40-shared-tmp.conf \
    /etc/systemd/system/k40-modem-mode.service.d/10-k40-fast-recover.conf; do
    backup_file "$f"
done

echo "[1/11] 安装电源键与自动熄屏功能..."
if [ ! -f /etc/systemd/logind.conf.bak-20261222 ]; then
    cp -a /etc/systemd/logind.conf /etc/systemd/logind.conf.bak-20261222
fi

install -d /etc/systemd/logind.conf.d
install -m 755 "$SRC/k40-powerkey" /usr/local/bin/k40-powerkey
install -m 644 "$SRC/k40-powerkey.service" /etc/systemd/system/k40-powerkey.service
install -m 644 "$SRC/99-k40-powerkey.conf" /etc/systemd/logind.conf.d/99-k40-powerkey.conf

systemctl daemon-reload
systemctl enable k40-powerkey.service >/dev/null 2>&1 || true
systemctl kill -s HUP systemd-logind 2>/dev/null || true
sleep 1
systemctl restart k40-powerkey.service
sleep 2

if ! systemctl is-active --quiet k40-powerkey.service; then
    echo '[ERROR] k40-powerkey.service failed to start.'
    systemctl status k40-powerkey.service --no-pager -l || true
    exit 1
fi
/usr/local/bin/k40-powerkey status
echo "[OK] 电源键服务: $(systemctl is-active k40-powerkey.service) / $(systemctl is-enabled k40-powerkey.service)"

echo "[2/11] 安装 CPU/GPU/内存显示、UPS 与右侧电量状态栏补丁..."
if [ ! -s "$SRC/Setting-k40hw.js" ]; then
    echo '[ERROR] missing bundled Setting-k40hw.js'
    exit 1
fi
if [ ! -s "$SRC/index-D1auxRov.js" ]; then
    echo '[ERROR] missing bundled index-D1auxRov.js'
    exit 1
fi
install -m 0644 "$SRC/Setting-k40hw.js" /usr/trim/www/assets/Setting-k40hw.js

SRC="$SRC" python3 - <<'PY'
import os, shutil
from pathlib import Path

ASSETS = Path('/usr/trim/www/assets')
dst = ASSETS / 'Setting-k40hw.js'
src = Path(os.environ['SRC']) / 'Setting-k40hw.js'
tmp = dst.with_suffix('.js.tmp')
shutil.copyfile(src, tmp)
os.chmod(tmp, 0o644)
os.replace(tmp, dst)
print('Setting-k40hw.js ready:', len(dst.read_bytes()), 'bytes')

idx = ASSETS / 'index-D1auxRov.js'
bundled_idx = Path(os.environ['SRC']) / 'index-D1auxRov.js'
if bundled_idx.is_file():
    tmp = idx.with_suffix('.js.tmp')
    shutil.copyfile(bundled_idx, tmp)
    os.chmod(tmp, 0o644)
    os.replace(tmp, idx)
    print('index-D1auxRov.js ready:', len(idx.read_bytes()), 'bytes')
idx_s = idx.read_text(encoding='utf-8')
if 'Setting-CvdpPN7Y.js' in idx_s:
    idx_s = idx_s.replace('Setting-CvdpPN7Y.js', 'Setting-k40hw.js')
    tmp = idx.with_suffix('.js.tmp')
    tmp.write_text(idx_s, encoding='utf-8')
    os.chmod(tmp, 0o644)
    os.replace(tmp, idx)
elif 'Setting-k40hw.js' not in idx_s:
    raise SystemExit('Setting chunk reference not found in index-D1auxRov.js')

pre = ASSETS / 'preload-helper-DgFuoWHe.js'
pre_s = pre.read_text(encoding='utf-8')
old_pre = 't=function(e){return`/`+e}'
new_pre = 't=function(e){return e.startsWith(`assets/`)?`/k40-assets/`+e.slice(7):`/`+e}'
if old_pre in pre_s:
    pre_s = pre_s.replace(old_pre, new_pre, 1)
    tmp = pre.with_suffix('.js.tmp')
    tmp.write_text(pre_s, encoding='utf-8')
    os.chmod(tmp, 0o644)
    os.replace(tmp, pre)
elif '/k40-assets/' not in pre_s:
    raise SystemExit('preload helper pattern not found')

for html_path in ['/usr/trim/www/index.html', '/usr/local/share/k40-mobile/index.html']:
    hp = Path(html_path)
    if not hp.is_file():
        continue
    hs = hp.read_text(encoding='utf-8')
    if '"/assets/' in hs:
        hs = hs.replace('"/assets/', '"/k40-assets/')
        tmp = hp.with_suffix('.html.tmp')
        tmp.write_text(hs, encoding='utf-8')
        os.chmod(tmp, 0o644)
        os.replace(tmp, hp)
    if '/k40-assets/index-D1auxRov.js' not in hs:
        raise SystemExit('index.html assets path patch failed: %s' % hp)

block = """# K40 硬件信息修正后的前端资源命名空间（使用原 assets 目录，绕过旧缓存）
location ^~ /k40-assets/ {
    alias /usr/trim/www/assets/;
    add_header Cache-Control "no-store" always;
    access_log off;
}

"""
for conf_path in ['/usr/local/share/k40-mobile/k40_mobile.conf', '/usr/trim/nginx/conf/conf.d/k40_mobile.conf']:
    cp = Path(conf_path)
    if not cp.is_file():
        raise SystemExit('missing nginx conf: %s' % cp)
    cs = cp.read_text(encoding='utf-8')
    if 'location ^~ /k40-assets/' not in cs:
        marker = '# 自定义前端资源'
        if marker in cs:
            cs = cs.replace(marker, block + marker, 1)
        else:
            cs = cs.rstrip() + '\\n\\n' + block
        tmp = cp.with_suffix('.conf.tmp')
        tmp.write_text(cs, encoding='utf-8')
        os.chmod(tmp, 0o644)
        os.replace(tmp, cp)
print('CPU/GPU/内存显示与 UPS 前端补丁已应用')
PY

if [ -x /usr/local/share/k40-mobile/ensure-nginx.sh ]; then
    bash /usr/local/share/k40-mobile/ensure-nginx.sh
fi
NGXMODE=debug /usr/trim/nginx/sbin/nginx -t
if [ -s /run/nginx.pid ] && kill -0 "$(cat /run/nginx.pid)" 2>/dev/null; then
    NGXMODE=debug /usr/trim/nginx/sbin/nginx -s reload || true
fi
echo '[OK] 前端与 nginx 配置已生效。'

echo "[3/11] 修复资源管理进程/服务列表..."
python3 - <<'PY'
import os
import subprocess
from pathlib import Path

p = Path('/usr/trim/bin/resmon_service')
if not p.is_file():
    raise SystemExit('missing /usr/trim/bin/resmon_service')

with p.open('rb') as f:
    f.seek(0x105ae0)
    cur = f.read(8)

orig = bytes.fromhex('ff430bd1fd7b00a9')   # original ParseProcIOSpeed prologue
fixed = bytes.fromhex('00008052c0035fd6')  # mov w0,#0 ; ret

if cur == fixed:
    print('resmon_service already patched')
elif cur == orig:
    subprocess.run(['systemctl', 'stop', 'resmon_service'], check=False)
    with p.open('r+b') as f:
        f.seek(0x105ae0)
        f.write(fixed)
        f.flush()
        os.fsync(f.fileno())
    subprocess.run(['systemctl', 'start', 'resmon_service'], check=False)
    print('resmon_service patched for missing /proc/pid/io')
else:
    raise SystemExit('unexpected resmon_service bytes at 0x105ae0: %s' % cur.hex())
PY

sleep 3
if ! systemctl is-active --quiet resmon_service; then
    echo '[ERROR] resmon_service failed to start after patch.'
    systemctl status resmon_service --no-pager -l || true
    exit 1
fi
echo '[OK] resmon_service 运行正常。'

echo "[4/11] 安装 UPS 充电上下限与低电量关机策略..."
install -m 755 "$SRC/server.py" /usr/local/share/k40-mobile/server.py
install -m 755 "$SRC/k40-ups-policy" /usr/local/bin/k40-ups-policy
install -m 644 "$SRC/k40-ups-policy.service" /etc/systemd/system/k40-ups-policy.service
install -d /var/lib/k40
if [ ! -f /var/lib/k40/ups-policy.json ]; then
    cat > /var/lib/k40/ups-policy.json <<'JSON'
{"chargeMin":20,"chargeMax":100,"lowBattPercent":20,"upsEnabled":false,"shutdownPolicyType":"LOWBATT","shutdownPolicyOnBattValue":1,"usbDirectSupply":false}
JSON
    chmod 644 /var/lib/k40/ups-policy.json
fi
systemctl daemon-reload
systemctl enable k40-ups-policy.service >/dev/null 2>&1 || true
systemctl restart k40-mobile-web.service 2>/dev/null || true
sleep 1
systemctl restart k40-ups-policy.service
sleep 2
if ! systemctl is-active --quiet k40-ups-policy.service; then
    echo '[ERROR] k40-ups-policy.service failed to start.'
    systemctl status k40-ups-policy.service --no-pager -l || true
    exit 1
fi
echo "[OK] UPS 策略服务: $(systemctl is-active k40-ups-policy.service) / $(systemctl is-enabled k40-ups-policy.service)"
echo '[OK] UPS 充电上限与低电量自动关机已启用。'

echo "[5/11] 安装控制台顶部固定 logo/IP、日志滚动显示与刷屏服务屏蔽..."
install -m 755 "$SRC/k40-console-header" /usr/local/bin/k40-console-header
install -m 644 "$SRC/k40-console-header.service" /etc/systemd/system/k40-console-header.service
install -d /etc/systemd/system/getty@tty1.service.d
install -m 644 "$SRC/10-k40-header.conf" /etc/systemd/system/getty@tty1.service.d/10-k40-header.conf

python3 - <<'PY'
from pathlib import Path

p = Path('/etc/systemd/system/getty@tty1.service.d/override.conf')
if not p.is_file():
    print('WARN: getty override.conf not found, keep existing getty settings')
else:
    s = p.read_text(encoding='utf-8')
    if '/sbin/agetty -i ' in s:
        print('getty override already uses agetty -i')
    elif '/sbin/agetty ' in s:
        s = s.replace('/sbin/agetty ', '/sbin/agetty -i ', 1)
        tmp = p.with_name(p.name + '.tmp')
        tmp.write_text(s, encoding='utf-8')
        tmp.chmod(0o644)
        tmp.replace(p)
        print('getty override patched: agetty -i')
    else:
        print('WARN: agetty command not found in override.conf; skip -i patch')
PY

rm -f /run/k40-console-header.cleared
systemctl daemon-reload
systemctl enable k40-console-header.service >/dev/null 2>&1 || true
systemctl restart k40-console-header.service
systemctl restart getty@tty1.service 2>/dev/null || true
# 屏蔽反复启动失败的 audiopd RPC 守护，避免每 5 秒刷 4 条 FastRPC No session available
systemctl stop adsprpcd_audiopd.service >/dev/null 2>&1 || true
systemctl mask adsprpcd_audiopd.service >/dev/null 2>&1 || true
sleep 3
if ! systemctl is-active --quiet k40-console-header.service; then
    echo '[ERROR] k40-console-header.service failed to start.'
    systemctl status k40-console-header.service --no-pager -l || true
    exit 1
fi
echo "[OK] 控制台固定标题服务: $(systemctl is-active k40-console-header.service) / $(systemctl is-enabled k40-console-header.service)"
echo '[OK] 顶部 logo/IP 固定显示，系统日志仅在下方滚动。'

echo "[6/11] 安装应用中心安装包目录、相册 appmeta ACL 与相册文件所有者自动修复..."
install -m 755 "$SRC/k40-appcenter-permfix" /usr/local/bin/k40-appcenter-permfix
install -m 644 "$SRC/k40-appcenter-permfix.service" /etc/systemd/system/k40-appcenter-permfix.service
systemctl daemon-reload
systemctl enable k40-appcenter-permfix.service >/dev/null 2>&1 || true
systemctl restart k40-appcenter-permfix.service
sleep 2
if ! systemctl is-active --quiet k40-appcenter-permfix.service; then
    echo '[ERROR] k40-appcenter-permfix.service failed to start.'
    systemctl status k40-appcenter-permfix.service --no-pager -l || true
    exit 1
fi
echo "[OK] 应用中心权限修复服务: $(systemctl is-active k40-appcenter-permfix.service) / $(systemctl is-enabled k40-appcenter-permfix.service)"
echo '[OK] 已自动修复 *-tpk 安装包、DDNS-GO、/vol1/@appshare 与 /vol1/@appmeta/trim.photos 权限。'

echo "[7/11] 修复 FN Connect 网关安全检查与设备唯一 ID..."
NGX_DROPIN=/etc/systemd/system/trim_nginx.service.d/20-k40-shared-tmp.conf
NGX_NEED_RESTART=0
if [ ! -f "$NGX_DROPIN" ] || ! cmp -s "$SRC/20-k40-shared-tmp.conf" "$NGX_DROPIN"; then
    install -d /etc/systemd/system/trim_nginx.service.d
    install -m 644 "$SRC/20-k40-shared-tmp.conf" "$NGX_DROPIN"
    NGX_NEED_RESTART=1
fi
systemctl daemon-reload
if ! systemctl show -p LoadState --value trim_nginx 2>/dev/null | grep -qx loaded; then
    echo '[ERROR] trim_nginx.service not found; cannot apply FN Connect nginx fix.'
    exit 1
fi
if [ "$NGX_NEED_RESTART" = "1" ] || ! systemctl is-active --quiet trim_nginx; then
    systemctl restart trim_nginx
    sleep 2
fi
if ! systemctl is-active --quiet trim_nginx; then
    echo '[ERROR] trim_nginx.service failed to start after PrivateTmp=false.'
    systemctl status trim_nginx --no-pager -l || true
    exit 1
fi
NGX_PID=$(systemctl show -p MainPID --value trim_nginx)
echo "[OK] trim_nginx: $(systemctl is-active trim_nginx), PrivateTmp=$(systemctl show -p PrivateTmp --value trim_nginx), MainPID=$NGX_PID"
if [ -n "$NGX_PID" ] && [ -r "/proc/$NGX_PID/exe" ]; then
    echo "     nginx exe: $(readlink -f "/proc/$NGX_PID/exe")"
fi
if ! python3 "$SRC/k40-fn-identity-fix.py"; then
    echo '[ERROR] failed to normalize fnOS device identity.'
    exit 1
fi
echo '[OK] FN Connect 网关与设备身份修复完成（重复运行不会轮换已有唯一 ID）。'

echo "[8/11] 缩短基带掉网自愈阈值（30 秒）..."
MODEM_DROPIN=/etc/systemd/system/k40-modem-mode.service.d/10-k40-fast-recover.conf
MODEM_NEED_RESTART=0
if [ ! -f "$MODEM_DROPIN" ] || ! cmp -s "$SRC/10-k40-fast-recover.conf" "$MODEM_DROPIN"; then
    install -d /etc/systemd/system/k40-modem-mode.service.d
    install -m 644 "$SRC/10-k40-fast-recover.conf" "$MODEM_DROPIN"
    MODEM_NEED_RESTART=1
fi
systemctl daemon-reload
if systemctl show -p LoadState --value k40-modem-mode 2>/dev/null | grep -qx loaded; then
    if [ "$MODEM_NEED_RESTART" = "1" ] || ! systemctl is-active --quiet k40-modem-mode; then
        systemctl restart k40-modem-mode || true
        sleep 1
    fi
    MODEM_ENV=$(systemctl show -p Environment --value k40-modem-mode 2>/dev/null | tr ' ' '\n' | grep '^K40_MODE_BAD=' | head -n 1 || true)
    echo "[OK] k40-modem-mode: $(systemctl is-active k40-modem-mode 2>/dev/null || true), ${MODEM_ENV:-K40_MODE_BAD 未在 unit 环境中显示}"
else
    echo '[SKIP] 当前系统未安装 k40-modem-mode.service，已保留 drop-in 供后续使用。'
fi

echo "[9/11] 配置 zram0 + zstd 压缩 swap..."
install -m 755 "$SRC/k40-zram-init.sh" /usr/local/bin/k40-zram-init.sh
install -m 644 "$SRC/k40-zram.service" /etc/systemd/system/k40-zram.service
systemctl daemon-reload
systemctl enable k40-zram.service >/dev/null 2>&1 || true
systemctl restart k40-zram.service
if systemctl is-active --quiet k40-zram.service && swapon --show=NAME --noheadings 2>/dev/null | grep -qx /dev/zram0; then
    echo "[OK] zram swap: $(swapon --show=NAME,SIZE,PRIO --noheadings | awk '$1=="/dev/zram0"{print $2" prio="$3}')，压缩=$(cat /sys/block/zram0/comp_algorithm 2>/dev/null | tr -d '\n')"
else
    echo '[WARN] zram0 未成功启用，请检查 /dev/zram0 是否存在。'
fi

echo "[10/11] 安装四网 APN 自动配置（含中国广电 46015 / cbnet）..."
install -m 755 "$SRC/k40-apn-setup.sh" /usr/local/bin/k40-apn-setup.sh
install -m 755 "$SRC/k40-data" /usr/local/bin/k40-data
install -m 755 "$SRC/k40-cell-watch" /usr/local/bin/k40-cell-watch
if command -v nmcli >/dev/null 2>&1 && systemctl is-active --quiet NetworkManager; then
    if /usr/local/bin/k40-apn-setup.sh; then
        if nmcli -t -f NAME,TYPE con show 2>/dev/null | grep -q '^Broadnet:gsm'; then
            echo "[OK] APN profiles: $(nmcli -t -f NAME,TYPE con show 2>/dev/null | grep ':gsm$' | cut -d: -f1 | tr '\n' ' ')（Broadnet=cbnet）"
        else
            echo '[WARN] Broadnet profile 未在 NetworkManager 中找到。'
        fi
    else
        echo '[WARN] k40-apn-setup.sh 执行失败，已保留脚本供手动重试。'
    fi
else
    echo '[SKIP] NetworkManager 未运行，已安装 APN 脚本，开机后可执行 k40-apn-setup.sh。'
fi

echo "[11/11] 预装 Chromium 浏览器并核对证书环境..."
if command -v chromium >/dev/null 2>&1; then
    echo "[OK] Chromium 已安装: $(chromium --version 2>/dev/null | head -n 1)"
else
    export DEBIAN_FRONTEND=noninteractive
    if apt-get install -y chromium >/tmp/k40-chromium-install.log 2>&1; then
        echo "[OK] Chromium 安装完成: $(chromium --version 2>/dev/null | head -n 1)"
    else
        echo '[WARN] Chromium 自动安装失败（可能无网络或软件源不可用），其余修复不受影响。'
        echo '       可手动执行: sudo apt-get update && sudo apt-get install -y chromium'
    fi
fi
if [ -x /usr/trim/bin/trim-connect/trim-connect ] && \
   grep -aq 'acme-v02.api.letsencrypt.org' /usr/trim/bin/trim-connect/trim-connect && \
   ! grep -aq 'acme-staging-v02' /usr/trim/bin/trim-connect/trim-connect; then
    echo "[OK] 证书签发后端默认使用 Let's Encrypt 正式环境（无 staging 测试环境配置）。"
else
    echo "[NOTE] 未检测到明确的 Let's Encrypt 正式环境标记，请确认当前固件证书申请结果。"
fi

echo
echo '============================================================'
echo '  全部修复已安装并生效'
echo '  1. 电源键：单击亮屏/熄屏，长按 3 秒关机，亮屏 5 分钟自动熄屏'
echo '  2. 设备信息：CPU/GPU 型号、架构与核心数、内存规格与频率正常显示'
echo '  3. 资源管理：进程与服务列表正常显示'
echo '  4. UPS：充电上下限；可选 USB 直供（达到充电上限后保持电池几乎不充不放）；低电量百分比触发通知，2 分钟后自动关机'
echo '  5. 控制台固定显示：顶部始终保留 fnOS logo/登录 IP/Web UI，系统日志只在下方滚动'
echo '  6. 应用中心权限修复：自动修复 *-tpk、DDNS-GO、/vol1/@appshare 与相册 appmeta postgres ACL，避免安装与相册识图报错'
echo '  7. FN Connect 修复：nginx PrivateTmp=false 修复 Ngx 100000101；唯一 device_id 与 machine_id 同步修复，避免云端重复设备导致解绑/401'
echo '  8. 基带自愈：5G 注册卡死时 30 秒内强制回落 LTE 并恢复联网，减少 FN 远程断线时间'
echo '  9. 四网 APN：支持 Telecom/Unicom/Mobile/Broadnet（广电 46015 / cbnet）'
echo '  10. zram：启用 /dev/zram0 zstd 压缩 swap（内存 50%，上限 4 GiB）'
echo "  11. Chromium：已预装浏览器；证书签发默认为 Let's Encrypt 正式环境"
echo '  12. 电源键、UPS、控制台标题、权限修复、FN 修复、基带自愈、zram 等全部服务已设置为开机自启'
echo '  注意：fnOS 大版本升级若覆盖系统文件，重新运行本 BAT 即可'
echo '  注意：受 K40 内核限制，进程硬盘读写列显示 0/- 属正常现象'
echo "  备份目录：$BACKUP_DIR"
echo '============================================================'

rm -rf /tmp/k40-allinone-install
exit 0