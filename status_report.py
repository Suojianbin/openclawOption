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
    action = sys.argv[1] if len(sys.argv) > 1 else "动作执行中..."
    result = sys.argv[2] if len(sys.argv) > 2 else "仍在处理，请稍候。"
    url = f"https://api.telegram.org/bot{TOKEN}/sendMessage"
    text = f"🔄 **执行反馈 - Agent**\n**动作：** {action}\n**状态：** {result}"
    requests.post(url, json={"chat_id": CHAT_ID, "text": text, "parse_mode": "Markdown"}, timeout=5)
    print("Report sent.")
except Exception as e:
    print("Failed to send report:", e)
