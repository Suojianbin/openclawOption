#!/usr/bin/env python3
import os
import sys

import requests

TOKEN_FILE = "/Users/suojianbin/.openclaw/secrets/telegram.bot.token"
TARGET_FILE = "/Users/suojianbin/.openclaw/timeout_admin_target.txt"


def resolve_chat_id():
    value = os.getenv("OPENCLAW_ADMIN_TARGET", "").strip()
    if value:
        return value
    try:
        with open(TARGET_FILE, "r") as f:
            value = f.read().strip()
            if value:
                return value
    except Exception:
        pass
    return ""

try:
    with open(TOKEN_FILE, "r") as f:
        TOKEN = f.read().strip()
    CHAT_ID = resolve_chat_id()
    if not CHAT_ID:
        raise RuntimeError(f"missing chat target: set OPENCLAW_ADMIN_TARGET or write {TARGET_FILE}")
    msg = sys.argv[1] if len(sys.argv) > 1 else "系统发生了未知异常"
    url = f"https://api.telegram.org/bot{TOKEN}/sendMessage"
    requests.post(url, json={"chat_id": CHAT_ID, "text": f"🚨 **Agent 紧急报告:**\n{msg}", "parse_mode": "Markdown"}, timeout=5)
    print("Alert sent successfully.")
except Exception as e:
    print("Failed to send alert:", e)
