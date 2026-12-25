#!/bin/bash
# K40 四网 APN：一条命令建好 移动/联通/电信/广电 四套 gsm profile，交给 k40-data 按卡自动选
# 用法：sh k40-apn-setup.sh
# 说明：
#   Telecom  apn=ctnet   电信 46003 / 46011 / 46012
#   Unicom   apn=3gnet   联通 46001 / 46006 / 46009（部分老卡可用 uninet）
#   Mobile   apn=cmnet   移动 46000 / 46002 / 46004 / 46007 / 46008
#   Broadnet apn=cbnet   广电 46015
# 四个 profile 默认 autoconnect=no，由 k40-data 每次只放开当前卡对应的那个，
# 避免 NetworkManager 用错 APN 反复拨号。
set -u

log(){ echo "[apn] $*"; }

backup=/root/apn-backup
mkdir -p "$backup"
cp -a /etc/NetworkManager/system-connections/*.nmconnection "$backup"/ 2>/dev/null
log "已备份现有 profile 到 $backup"

add_or_fix(){
  local name="$1" apn="$2"
  if nmcli -g connection.id con show "$name" >/dev/null 2>&1; then
    nmcli con mod "$name" gsm.apn "$apn" >/dev/null
    log "$name 已存在，APN 修正为 $apn"
  else
    nmcli con add type gsm con-name "$name" apn "$apn" >/dev/null
    log "$name 新建，APN=$apn"
  fi
  nmcli con mod "$name" \
    connection.autoconnect no \
    connection.autoconnect-retries 0 \
    ipv4.method auto ipv6.method auto >/dev/null
}

add_or_fix Telecom  ctnet
add_or_fix Unicom   3gnet
add_or_fix Mobile   cmnet
add_or_fix Broadnet cbnet

log "当前蜂窝 profile："
nmcli -t -f NAME,TYPE,AUTOCONNECT con show | grep gsm | while IFS=: read -r n t a; do
  printf '  %-8s apn=%-7s autoconnect=%s\n' "$n" "$(nmcli -g gsm.apn con show "$n")" "$a"
done

log "当前卡识别结果：$(k40-data profile)（运营商 $(mmcli -m any 2>/dev/null | sed -n 's/.*operator id: *//p' | head -1)）"
