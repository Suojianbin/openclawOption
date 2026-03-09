#!/usr/bin/env python3
import json
import os
import re
import time
import urllib.error
import urllib.request
import urllib.parse
from datetime import datetime

STATE_DIR = os.path.expanduser("~/.openclaw")
LOG_FILE = os.path.join(STATE_DIR, "logs", "gateway.err.log")
STATE_FILE = os.path.join(STATE_DIR, "timeout_alert_state.json")
CONFIG_FILE = os.path.join(STATE_DIR, "openclaw.json")
DAEMON_LOG = os.path.join(STATE_DIR, "logs", "timeout_alert_daemon.log")
TELEGRAM_TOKEN_FILE = os.path.join(STATE_DIR, "secrets", "telegram.bot.token")

TIMEOUT_RE = re.compile(r"embedded run timeout:\s+runId=([0-9a-fA-F-]+)\s+sessionId=([^\s]+)\s+timeoutMs=(\d+)")
LLM_TIMEOUT_RE = re.compile(r"embedded run agent end:\s+runId=([0-9a-fA-F-]+)\s+isError=true\s+error=LLM request timed out\.?")


def log(msg: str) -> None:
    ts = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    line = f"[{ts}] {msg}\n"
    with open(DAEMON_LOG, "a", encoding="utf-8") as f:
        f.write(line)


def load_json(path: str, fallback):
    try:
        with open(path, "r", encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return fallback


def save_json(path: str, data) -> None:
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    os.replace(tmp, path)


def resolve_admin_target() -> str:
    env_target = os.getenv("OPENCLAW_ADMIN_TARGET", "").strip()
    if env_target:
        return env_target
    target_file = os.path.join(STATE_DIR, "timeout_admin_target.txt")
    try:
        with open(target_file, "r", encoding="utf-8") as f:
            v = f.read().strip()
            if v:
                return v
    except Exception:
        pass

    cfg = load_json(CONFIG_FILE, {})
    tg = cfg.get("channels", {}).get("telegram", {}) if isinstance(cfg, dict) else {}
    allow_from = tg.get("allowFrom", []) if isinstance(tg, dict) else []
    if isinstance(allow_from, list):
        for item in allow_from:
            if isinstance(item, str) and item.isdigit():
                return item
    return ""


def send_alert(run_id: str, session_id: str, timeout_ms: str, target: str, kind: str = "embedded-timeout") -> bool:
    if kind == "llm-timeout":
        text = (
            "⚠️ OpenClaw LLM超时告警\\n"
            f"- runId: {run_id}\\n"
            f"- sessionId: {session_id or 'unknown'}\\n"
            f"- timeoutMs: {timeout_ms or 'unknown'}\\n"
            "检测到 LLM request timed out，请检查模型服务与网关负载。"
        )
    else:
        text = (
            "⚠️ OpenClaw 任务超时告警\\n"
            f"- runId: {run_id}\\n"
            f"- sessionId: {session_id}\\n"
            f"- timeoutMs: {timeout_ms}\\n"
            "请检查该会话任务是否卡住或模型是否无响应。"
        )
    try:
        with open(TELEGRAM_TOKEN_FILE, "r", encoding="utf-8") as f:
            token = f.read().strip()
        if not token:
            log(f"alert send failed runId={run_id} reason=empty_token")
            return False
        url = f"https://api.telegram.org/bot{token}/sendMessage"
        payload = {
            "chat_id": target,
            "text": text,
        }
        encoded = urllib.parse.urlencode(payload).encode("utf-8")
        req = urllib.request.Request(url, data=encoded, method="POST")
        with urllib.request.urlopen(req, timeout=8) as resp:
            body = resp.read().decode("utf-8", errors="ignore")
            if "\"ok\":true" in body:
                log(f"alert sent runId={run_id} target={target}")
                return True
            log(f"alert send failed runId={run_id} api_body={body[:200]}")
            return False
    except urllib.error.HTTPError as e:
        body = ""
        try:
            body = e.read().decode("utf-8", errors="ignore")
        except Exception:
            pass
        log(f"alert send http_error runId={run_id} code={e.code} body={body[:200]}")
        return False
    except Exception as e:
        log(f"alert send exception runId={run_id} err={e}")
        return False


def ensure_state():
    state = load_json(STATE_FILE, {})
    if not isinstance(state, dict):
        state = {}
    state.setdefault("offset", 0)
    state.setdefault("seenRunIds", [])
    if not isinstance(state["seenRunIds"], list):
        state["seenRunIds"] = []
    return state


def trim_seen(seen):
    # Keep recent IDs only, avoid unlimited growth
    if len(seen) > 1000:
        return seen[-500:]
    return seen


def loop_once(state):
    if not os.path.exists(LOG_FILE):
        return state

    current_size = os.path.getsize(LOG_FILE)
    offset = int(state.get("offset", 0))
    seen = state.get("seenRunIds", [])
    if offset > current_size:
        # log rotated or truncated
        offset = 0
    elif offset <= 0:
        # first run: start from EOF to avoid flooding historical alerts
        offset = current_size

    target = resolve_admin_target()

    with open(LOG_FILE, "r", encoding="utf-8", errors="ignore") as f:
        f.seek(offset)
        for line in f:
            m = TIMEOUT_RE.search(line)
            if m:
                run_id, session_id, timeout_ms = m.group(1), m.group(2), m.group(3)
                if run_id not in seen and send_alert(run_id, session_id, timeout_ms, target, kind="embedded-timeout"):
                    seen.append(run_id)
                continue

            m2 = LLM_TIMEOUT_RE.search(line)
            if m2:
                run_id = m2.group(1)
                if run_id not in seen and send_alert(run_id, "unknown", "unknown", target, kind="llm-timeout"):
                    seen.append(run_id)
        state["offset"] = f.tell()

    state["seenRunIds"] = trim_seen(seen)
    save_json(STATE_FILE, state)
    return state


def main():
    log("timeout alert daemon started")
    state = ensure_state()
    save_json(STATE_FILE, state)
    while True:
        try:
            state = loop_once(state)
        except Exception as e:
            log(f"loop exception: {e}")
        time.sleep(2)


if __name__ == "__main__":
    main()
