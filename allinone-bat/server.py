#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""K40 mobile network local API for fnOS Web UI (127.0.0.1:17999).

Wraps k40-data / k40-modem-mode helpers / ModemManager mmcli / NetworkManager nmcli.
Only listens on loopback; nginx exposes it same-origin under /k40-mobile-api/.
"""
import json
import os
import re
import subprocess
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit

HOST = "127.0.0.1"
PORT = 17999
LOG_FILE = "/var/log/k40-mobile-web.log"
UPS_CONFIG_PATH = "/var/lib/k40/ups-policy.json"
UPS_CONFIG_DEFAULT = {
    "chargeMin": 20,
    "chargeMax": 100,
    "lowBattPercent": 20,
    "upsEnabled": False,
    "shutdownPolicyType": "LOWBATT",
    "shutdownPolicyOnBattValue": 1,
    "usbDirectSupply": False,
}
PROFILES = ("Unicom", "Telecom", "Mobile", "Broadnet")
PROFILE_LABELS = {"Unicom": "中国联通", "Telecom": "中国电信", "Mobile": "中国移动", "Broadnet": "中国广电"}
APN_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$")
ANSI_RE = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")
ENV = dict(os.environ)
ENV["PATH"] = "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
ACTION_LOCK = threading.Lock()


def log(msg):
    try:
        with open(LOG_FILE, "a", encoding="utf-8") as f:
            f.write("%s %s\n" % (time.strftime("%Y-%m-%d %H:%M:%S"), msg))
    except Exception:
        pass


def run_cmd(args, timeout=10):
    try:
        p = subprocess.run(
            args,
            capture_output=True,
            text=True,
            errors="replace",
            timeout=timeout,
            env=ENV,
        )
        return (
            p.returncode,
            ANSI_RE.sub("", p.stdout or ""),
            ANSI_RE.sub("", p.stderr or ""),
        )
    except subprocess.TimeoutExpired as e:
        out = e.stdout.decode("utf-8", "replace") if isinstance(e.stdout, bytes) else (e.stdout or "")
        err = e.stderr.decode("utf-8", "replace") if isinstance(e.stderr, bytes) else (e.stderr or "")
        return 124, ANSI_RE.sub("", out), ANSI_RE.sub("", (err + "\n执行超时").strip())
    except FileNotFoundError:
        return 127, "", "找不到命令: %s" % args[0]
    except Exception as e:
        return 1, "", str(e)


def read_text(path, limit=4096):
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as f:
            return f.read(limit)
    except Exception:
        return ""


def read_int(path):
    try:
        with open(path, "r", encoding="utf-8") as f:
            return int(f.read().strip())
    except Exception:
        return None


def tail_lines(path, max_lines=4, max_bytes=8192):
    try:
        with open(path, "rb") as f:
            f.seek(0, os.SEEK_END)
            size = f.tell()
            f.seek(max(0, size - max_bytes))
            data = f.read().decode("utf-8", "replace")
    except Exception:
        return []
    lines = []
    for line in data.splitlines():
        line = "".join(ch for ch in line if ch >= " " or ch == "\t").strip()
        if line:
            lines.append(line[:280])
    return lines[-max_lines:]


def load_ups_config():
    cfg = dict(UPS_CONFIG_DEFAULT)
    try:
        with open(UPS_CONFIG_PATH, "r", encoding="utf-8") as f:
            data = json.load(f)
        if isinstance(data, dict):
            cfg.update(data)
    except Exception:
        pass
    try:
        cfg["chargeMin"] = max(0, min(100, int(cfg.get("chargeMin", 20))))
    except Exception:
        cfg["chargeMin"] = 20
    try:
        cfg["chargeMax"] = max(0, min(100, int(cfg.get("chargeMax", 100))))
    except Exception:
        cfg["chargeMax"] = 100
    if cfg["chargeMin"] >= cfg["chargeMax"]:
        cfg["chargeMin"] = max(0, cfg["chargeMax"] - 1)
    try:
        cfg["lowBattPercent"] = max(17, min(99, int(cfg.get("lowBattPercent", 20))))
    except Exception:
        cfg["lowBattPercent"] = 20
    cfg["upsEnabled"] = bool(cfg.get("upsEnabled", False))
    cfg["usbDirectSupply"] = bool(cfg.get("usbDirectSupply", False))
    if str(cfg.get("shutdownPolicyType", "LOWBATT")).upper() in ("LOWBATT", "ONBATT"):
        cfg["shutdownPolicyType"] = str(cfg.get("shutdownPolicyType", "LOWBATT")).upper()
    else:
        cfg["shutdownPolicyType"] = "LOWBATT"
    try:
        cfg["shutdownPolicyOnBattValue"] = max(1, min(999, int(cfg.get("shutdownPolicyOnBattValue", 1))))
    except Exception:
        cfg["shutdownPolicyOnBattValue"] = 1
    return cfg


def save_ups_config(payload):
    cfg = load_ups_config()
    errors = []
    for key, lo, hi in (("chargeMin", 0, 100), ("chargeMax", 0, 100)):
        if key in payload:
            try:
                v = int(payload.get(key))
            except Exception:
                errors.append("%s 必须是整数" % key)
                continue
            if v < lo or v > hi:
                errors.append("%s 超出范围 (%d-%d)" % (key, lo, hi))
                continue
            cfg[key] = v
    if cfg["chargeMin"] >= cfg["chargeMax"]:
        errors.append("充电下限必须小于充电上限")
    if "lowBattPercent" in payload:
        try:
            v = int(payload.get("lowBattPercent"))
            if v < 17 or v > 99:
                raise ValueError()
            cfg["lowBattPercent"] = v
        except Exception:
            errors.append("低电量百分比必须是 17-99 的整数（系统内置 15% 低电量保护）")
    if "upsEnabled" in payload:
        cfg["upsEnabled"] = bool(payload.get("upsEnabled"))
    if "usbDirectSupply" in payload:
        cfg["usbDirectSupply"] = bool(payload.get("usbDirectSupply"))
    if "shutdownPolicyType" in payload:
        p = str(payload.get("shutdownPolicyType") or "").upper()
        if p not in ("LOWBATT", "ONBATT"):
            errors.append("关机等待方式无效")
        else:
            cfg["shutdownPolicyType"] = p
    if "shutdownPolicyOnBattValue" in payload:
        try:
            cfg["shutdownPolicyOnBattValue"] = max(1, min(999, int(payload.get("shutdownPolicyOnBattValue"))))
        except Exception:
            errors.append("等待时间无效")
    if errors:
        return None, "；".join(errors)
    try:
        os.makedirs(os.path.dirname(UPS_CONFIG_PATH), exist_ok=True)
        tmp = UPS_CONFIG_PATH + ".tmp"
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(cfg, f, ensure_ascii=False, indent=2)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, UPS_CONFIG_PATH)
    except Exception as e:
        log("save ups config error: %r" % (e,))
        return None, "保存 UPS 配置失败: %s" % e
    return cfg, ""


def mm_field(raw, key):
    pat = re.compile(r"\|\s*" + re.escape(key) + r":\s*(.*?)\s*$")
    for line in raw.splitlines():
        m = pat.search(line)
        if m:
            return m.group(1).strip()
    return ""


def split_terse(line):
    # nmcli -t escapes ':' as '\:' and '\' as '\\'
    parts, buf, esc = [], [], False
    for ch in line:
        if esc:
            buf.append(ch)
            esc = False
        elif ch == "\\":
            esc = True
        elif ch == ":":
            parts.append("".join(buf))
            buf = []
        else:
            buf.append(ch)
    parts.append("".join(buf))
    return parts


def get_connections():
    rc, out, _ = run_cmd(
        ["nmcli", "-t", "-f", "NAME,TYPE,DEVICE,AUTOCONNECT,STATE", "con", "show"],
        timeout=5,
    )
    conns = []
    if rc == 0:
        for line in out.splitlines():
            parts = split_terse(line)
            if len(parts) < 5:
                continue
            name, typ, dev, autoconn, state = parts[:5]
            if typ != "gsm":
                continue
            conns.append(
                {
                    "name": name,
                    "device": dev,
                    "autoconnect": autoconn == "yes",
                    "state": state or "",
                }
            )
    return conns


def profile_apn(name):
    rc, out, _ = run_cmd(["nmcli", "-g", "gsm.apn", "con", "show", name], timeout=4)
    if rc != 0:
        return ""
    return out.strip()


def parse_ip_addrs():
    v4, v6 = {}, {}
    for fam, flags, store in (("inet", ["ip", "-o", "-4", "addr", "show"], v4),
                              ("inet6", ["ip", "-o", "-6", "addr", "show"], v6)):
        rc, out, _ = run_cmd(flags, timeout=4)
        if rc != 0:
            continue
        for line in out.splitlines():
            m = re.match(r"^\d+:\s+(\S+)\s+" + fam + r"\s+(\S+)", line)
            if not m:
                continue
            iface, addr = m.group(1), m.group(2)
            # strip @peer suffix on iface name if any
            iface = iface.split("@")[0]
            if fam == "inet6" and addr.lower().startswith("fe80"):
                continue
            store.setdefault(iface, []).append(addr)
    return v4, v6


def default_route():
    rc, out, _ = run_cmd(["ip", "-4", "route", "show", "default"], timeout=4)
    best = None
    if rc == 0:
        for line in out.splitlines():
            m = re.search(r"dev\s+(\S+)", line)
            if not m:
                continue
            dev = m.group(1)
            mm = re.search(r"metric\s+(\d+)", line)
            metric = int(mm.group(1)) if mm else 0
            if best is None or metric < best[0]:
                best = (metric, dev)
    if not best:
        return {"kind": "none", "device": ""}
    dev = best[1]
    kind = "cellular" if dev.startswith("qmapmux") or dev.startswith("mhi_") else "other"
    return {"kind": kind, "device": dev}


def status():
    data_state = read_text("/var/lib/k40/mobile-data", 32).strip()
    if data_state not in ("on", "off"):
        data_state = "on"

    rc, radio_out, _ = run_cmd(["nmcli", "-t", "-f", "WWAN", "radio"], timeout=4)
    wwan_radio = radio_out.strip() if rc == 0 else "unknown"

    conns = get_connections()
    conn_map = {c["name"]: c for c in conns}
    active_profile = ""
    for c in conns:
        if c["state"] == "activated":
            active_profile = c["name"]
            break
    if not active_profile:
        for c in conns:
            if c["state"] in ("activating", "deactivating"):
                active_profile = c["name"]
                break
    gsm_connected = any(c["state"] == "activated" for c in conns)

    rc, cur_out, _ = run_cmd(["k40-data", "profile"], timeout=4)
    cur_profile = cur_out.strip() if rc == 0 else ""
    if cur_profile not in PROFILES:
        cur_profile = ""

    rc, mm_raw, _ = run_cmd(["mmcli", "-m", "any"], timeout=5)
    modem_present = rc == 0 and bool(re.search(r"/Modem/\d+", mm_raw))
    mm = {
        "state": "unknown",
        "power_state": "",
        "access_tech": "",
        "signal_percent": None,
        "signal_raw": "",
        "operator_id": "",
        "operator_name": "",
        "registration": "",
        "packet_service_state": "",
        "allowed_modes": "",
        "preferred_mode": "",
        "mode": "auto",
    }
    if modem_present:
        state_val = mm_field(mm_raw, "state") or "unknown"
        sig_raw = mm_field(mm_raw, "signal quality")
        sm = re.search(r"(\d+)\s*%", sig_raw)
        mm.update(
            {
                "state": state_val,
                "power_state": mm_field(mm_raw, "power state"),
                "access_tech": mm_field(mm_raw, "access tech"),
                "signal_raw": sig_raw,
                "signal_percent": int(sm.group(1)) if sm else None,
                "operator_id": mm_field(mm_raw, "operator id"),
                "operator_name": mm_field(mm_raw, "operator name"),
                "registration": mm_field(mm_raw, "registration"),
                "packet_service_state": mm_field(mm_raw, "packet service state"),
            }
        )
        m = re.search(r"\|\s*current:\s*allowed:\s*([^;]+);\s*preferred:\s*(\S+)", mm_raw)
        if m:
            allowed = m.group(1).strip()
            preferred = m.group(2).strip()
            mm["allowed_modes"] = allowed
            mm["preferred_mode"] = preferred
            if "5g" in preferred:
                mm["mode"] = "5g"
            elif "4g" in preferred:
                mm["mode"] = "4g"
            else:
                mm["mode"] = "auto"

    v4, v6 = parse_ip_addrs()
    ifaces = [i for i in list(v4.keys()) + list(v6.keys()) if i.startswith("qmapmux")]
    iface = ""
    if ifaces:
        iface = sorted(set(ifaces), key=lambda x: (x not in v4, x))[0]
    ipv4 = v4.get(iface, []) if iface else []
    ipv6 = v6.get(iface, []) if iface else []
    rx_bytes = read_int("/sys/class/net/%s/statistics/rx_bytes" % iface) if iface else None
    tx_bytes = read_int("/sys/class/net/%s/statistics/tx_bytes" % iface) if iface else None
    if (rx_bytes in (None, 0)) and gsm_connected:
        rc, bout, _ = run_cmd(["mmcli", "-m", "any", "-b", "1"], timeout=4)
        if rc == 0:
            mrx = re.search(r"(?:total-)?bytes rx:\s*(\d+)", bout)
            mtx = re.search(r"(?:total-)?bytes tx:\s*(\d+)", bout)
            if mrx:
                rx_bytes = int(mrx.group(1))
            if mtx:
                tx_bytes = int(mtx.group(1))

    profiles = []
    for name in PROFILES:
        c = conn_map.get(name)
        profiles.append(
            {
                "name": name,
                "label": PROFILE_LABELS.get(name, name),
                "exists": bool(c),
                "apn": profile_apn(name) if c else "",
                "autoconnect": bool(c and c["autoconnect"]),
                "state": c["state"] if c else "",
                "current": name == cur_profile,
                "active": name == active_profile,
            }
        )

    logs = []
    for line in tail_lines("/var/log/k40-data.log", 4):
        logs.append({"src": "data", "line": line})
    for line in tail_lines("/var/log/k40-cell-watch.log", 4):
        logs.append({"src": "watch", "line": line})

    return {
        "timestamp": int(time.time()),
        "data": data_state,
        "wwan_radio": wwan_radio,
        "modem_present": modem_present,
        "mm": mm,
        "gsm_connected": gsm_connected,
        "active_profile": active_profile,
        "current_profile": cur_profile,
        "profiles": profiles,
        "iface": iface,
        "ipv4": ipv4,
        "ipv6": ipv6,
        "rx_bytes": rx_bytes,
        "tx_bytes": tx_bytes,
        "default_route": default_route(),
        "logs": logs[-8:],
    }


def do_action(payload):
    action = str(payload.get("action") or "").strip()
    if action == "refresh":
        return True, "已刷新"
    if not ACTION_LOCK.acquire(blocking=False):
        return False, "已有操作正在执行，请稍候"
    try:
        st = status()
        if action == "data_on":
            rc, out, err = run_cmd(["k40-data", "on"], timeout=45)
            log("action data_on rc=%s err=%s" % (rc, (err or "").strip()[:200]))
            if rc != 0:
                return False, "开启数据失败：%s" % ((err or out or "未知错误").strip()[:200])
            return True, "已请求开启移动数据，等待网络连接"

        if action == "data_off":
            rc, out, err = run_cmd(["k40-data", "off"], timeout=20)
            log("action data_off rc=%s err=%s" % (rc, (err or "").strip()[:200]))
            if rc != 0:
                return False, "关闭数据失败：%s" % ((err or out or "未知错误").strip()[:200])
            return True, "已关闭移动数据（信号与注册保持）"

        if action == "reconnect":
            if st["data"] == "off":
                return False, "移动数据已关闭，请先开启数据再重连"
            p = st["current_profile"] or st["active_profile"]
            if not p and st["profiles"]:
                p = st["profiles"][0]["name"]
            if p not in PROFILES:
                return False, "未找到可用的运营商配置"
            run_cmd(["nmcli", "con", "down", p], timeout=15)
            time.sleep(1)
            rc, out, err = run_cmd(["k40-data", "on"], timeout=45)
            log("action reconnect profile=%s rc=%s err=%s" % (p, rc, (err or "").strip()[:200]))
            if rc != 0:
                return False, "重连失败：%s" % ((err or out or "未知错误").strip()[:200])
            return True, "已触发重新连接（%s）" % p

        if action == "set_mode":
            mode = str(payload.get("mode") or "").strip().lower()
            if mode not in ("5g", "4g"):
                return False, "不支持的网络模式"
            if not st["modem_present"]:
                return False, "未检测到基带"
            if mode == "4g":
                run_cmd(["k40-qmi-rat", "set", "lte"], timeout=12)
                rc, out, err = run_cmd(
                    ["mmcli", "-m", "any", "--set-allowed-modes=2g|4g", "--set-preferred-mode=4g"],
                    timeout=15,
                )
            else:
                rc, out, err = run_cmd(
                    ["mmcli", "-m", "any", "--set-allowed-modes=2g|4g|5g", "--set-preferred-mode=5g"],
                    timeout=15,
                )
                run_cmd(["k40-qmi-rat", "set", "lte,5gnr"], timeout=12)
            log("action set_mode mode=%s rc=%s err=%s" % (mode, rc, (err or "").strip()[:200]))
            if rc != 0:
                return False, "设置网络模式失败：%s" % ((err or out or "未知错误").strip()[:200])
            return True, ("已切换为 5G 优先，正在重新注册网络" if mode == "5g" else "已切换为 4G 优先（LTE），正在重新注册网络")

        if action == "set_apn":
            profile = str(payload.get("profile") or "").strip()
            apn = str(payload.get("apn") or "").strip()
            if profile not in PROFILES:
                return False, "无效的运营商配置"
            if not APN_RE.match(apn):
                return False, "APN 格式无效（仅允许字母、数字、点、下划线、短横线，最长 64 位）"
            rc, out, err = run_cmd(["nmcli", "con", "mod", profile, "gsm.apn", apn], timeout=10)
            log("action set_apn profile=%s apn=%s rc=%s err=%s" % (profile, apn, rc, (err or "").strip()[:200]))
            if rc != 0:
                return False, "保存 APN 失败：%s" % ((err or out or "未知错误").strip()[:200])
            target = st["current_profile"] or st["active_profile"]
            if profile == target and st["data"] == "on":
                run_cmd(["nmcli", "con", "down", profile], timeout=15)
                time.sleep(1)
                rc2, out2, err2 = run_cmd(["k40-data", "on"], timeout=45)
                if rc2 != 0:
                    return False, "APN 已保存，但重新拨号失败：%s" % ((err2 or out2 or "未知错误").strip()[:200])
                return True, "APN 已保存，正在使用新 APN 重新拨号"
            return True, "APN 已保存（当前不是活动配置或数据已关闭，下次连接生效）"

        return False, "未知操作"
    finally:
        ACTION_LOCK.release()


class Handler(BaseHTTPRequestHandler):
    server_version = "K40Mobile/1.0"
    protocol_version = "HTTP/1.1"

    def log_message(self, fmt, *args):
        # keep access logging minimal
        pass

    def _send_json(self, code, obj):
        body = json.dumps(obj, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        try:
            self.wfile.write(body)
        except Exception:
            pass

    def _authorized(self):
        return self.headers.get("X-K40-Mobile", "") == "1"

    def _path(self):
        return urlsplit(self.path).path

    def do_GET(self):
        path = self._path()
        if not self._authorized():
            self._send_json(403, {"ok": False, "error": "forbidden"})
            return
        if path in ("/status", "/"):
            try:
                st = status()
                st["ok"] = True
                self._send_json(200, st)
            except Exception as e:
                log("status error: %r" % (e,))
                self._send_json(500, {"ok": False, "error": "读取状态失败: %s" % e})
            return
        if path == "/health":
            self._send_json(200, {"ok": True})
            return
        if path == "/ups-config":
            cfg = load_ups_config()
            cfg["ok"] = True
            self._send_json(200, cfg)
            return
        self._send_json(404, {"ok": False, "error": "not found"})

    def do_POST(self):
        path = self._path()
        if not self._authorized():
            self._send_json(403, {"ok": False, "error": "forbidden"})
            return
        if path not in ("/action", "/ups-config"):
            self._send_json(404, {"ok": False, "error": "not found"})
            return
        try:
            length = int(self.headers.get("Content-Length") or "0")
        except ValueError:
            length = 0
        if length <= 0 or length > 8192:
            self._send_json(400, {"ok": False, "error": "invalid body"})
            return
        try:
            raw = self.rfile.read(length)
            payload = json.loads(raw.decode("utf-8"))
            if not isinstance(payload, dict):
                raise ValueError("not object")
        except Exception:
            self._send_json(400, {"ok": False, "error": "请求格式错误"})
            return
        try:
            if path == "/ups-config":
                cfg, err = save_ups_config(payload)
                if cfg is None:
                    self._send_json(400, {"ok": False, "error": err})
                    return
                cfg["ok"] = True
                log("ups config saved: %s" % json.dumps(cfg, ensure_ascii=False))
                self._send_json(200, cfg)
                return
            ok, msg = do_action(payload)
            st = status()
            self._send_json(
                200 if ok else 400,
                {"ok": ok, "message": msg, "error": "" if ok else msg, "data": st},
            )
        except Exception as e:
            log("action error: %r" % (e,))
            self._send_json(500, {"ok": False, "error": "操作异常: %s" % e})


class Server(ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = True


def main():
    log("k40-mobile-web starting on %s:%d" % (HOST, PORT))
    httpd = Server((HOST, PORT), Handler)
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        httpd.server_close()


if __name__ == "__main__":
    main()