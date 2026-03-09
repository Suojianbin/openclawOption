#!/bin/bash
# AI 资讯收集脚本
# 每天早上 10:00 执行，自动拉取 AI 资讯并推送到 Telegram（通过 openclaw CLI）

set -euo pipefail

LOG_DIR="/Users/suojianbin/.openclaw/workspace/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/AI_news.log"
ALERT_SCRIPT="/Users/suojianbin/.openclaw/workspace/send_alert.py"

timestamp() { date '+%Y-%m-%d %H:%M:%S'; }

log() {
    local ts
    ts=$(timestamp)
    echo "[$ts] $1" >> "$LOG_FILE"
    echo "[$ts] $1"
}

alert() {
    local msg="$1"
    if [[ -f "$ALERT_SCRIPT" ]]; then
        python3 "$ALERT_SCRIPT" "$msg" >/dev/null 2>&1 || true
    fi
}

log "=== AI 资讯每日推送 ==="
log "检查 Telegram 渠道..."

# 收集 AI 资讯（返回纯文本，每条换行）
collect_news() {
    python3 - <<'PY'
import json
import re
import sys
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET

def fetch(url, headers=None, timeout=10):
    default_headers = {
        "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122 Safari/537.36",
        "Accept": "*/*",
    }
    req = urllib.request.Request(url, headers=headers or default_headers)
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read().decode('utf-8', errors='ignore')

out = []

# 1) Hacker News via Algolia API
try:
    hn = fetch("https://hn.algolia.com/api/v1/search_by_date?query=AI&tags=story&hitsPerPage=3")
    hits = json.loads(hn).get("hits", [])[:3]
    for h in hits:
        title = (h.get("title") or h.get("story_title") or "").strip()
        url = (h.get("url") or h.get("story_url") or "").strip()
        if title:
            out.append(f"HN - {title}" + (f" | {url}" if url else ""))
except Exception as e:
    out.append(f"HN 抓取失败: {e}")

# 2) Reddit (if not blocked)
try:
    ml = fetch("https://www.reddit.com/r/MachineLearning/top.json?t=day&limit=3&raw_json=1")
    j = json.loads(ml)
    posts = j.get("data", {}).get("children", [])[:3]
    for p in posts:
        title = p.get("data", {}).get("title", "")
        link = p.get("data", {}).get("url", "")
        if title:
            out.append(f"r/MachineLearning - {title}" + (f" | {link}" if link else ""))
except Exception as e:
    out.append(f"r/MachineLearning 抓取失败: {e}")

try:
    ai = fetch("https://www.reddit.com/r/artificial/top.json?t=day&limit=3&raw_json=1")
    j = json.loads(ai)
    posts = j.get("data", {}).get("children", [])[:3]
    for p in posts:
        title = p.get("data", {}).get("title", "")
        link = p.get("data", {}).get("url", "")
        if title:
            out.append(f"r/artificial - {title}" + (f" | {link}" if link else ""))
except Exception as e:
    out.append(f"r/artificial 抓取失败: {e}")

# 3) arXiv cs.AI RSS
try:
    xml_text = fetch("https://rss.arxiv.org/rss/cs.AI")
    root = ET.fromstring(xml_text)
    items = root.findall(".//item")[:3]
    for it in items:
        title = (it.findtext("title") or "").strip()
        link = (it.findtext("link") or "").strip()
        if title:
            out.append(f"arXiv cs.AI - {title}" + (f" | {link}" if link else ""))
except Exception as e:
    out.append(f"arXiv 抓取失败: {e}")

# Guarantee useful content even when sources fail
cleaned = []
for line in out:
    line = re.sub(r"\s+", " ", line).strip()
    if line:
        cleaned.append(line)

if not cleaned:
    cleaned = [
        "今日自动抓取未命中，建议手动查看：",
        "1) https://news.ycombinator.com/",
        "2) https://www.reddit.com/r/MachineLearning/",
        "3) https://arxiv.org/list/cs.AI/recent",
    ]

sys.stdout.write('\n'.join(cleaned[:12]))
PY
}

# 生成推送消息
generate_message() {
    local news
    news="$1"
    if [[ -z "${news// /}" ]]; then
        echo -e "🤖 AI 每日资讯 - 暂无新内容"
    else
        echo -e "🤖 AI 每日资讯\n====================\n$news\n\n数据来源: Hacker News / Reddit (r/MachineLearning, r/artificial)"
    fi
}

# Telegram 发送：优先使用 openclaw（数值 chat id），失败时回退到直接调用 Bot API
TARGET_FILE="/Users/suojianbin/.openclaw/timeout_admin_target.txt"

resolve_chat_id() {
    if [[ -n "${OPENCLAW_ADMIN_TARGET:-}" ]]; then
        echo "$OPENCLAW_ADMIN_TARGET"
        return 0
    fi
    if [[ -f "$TARGET_FILE" ]]; then
        tr -d '\r' < "$TARGET_FILE" | head -n 1
        return 0
    fi
    return 1
}

CHAT_ID="$(resolve_chat_id || true)"

push_telegram_direct() {
    local message token_file token resp status
    message="$1"
    if [[ -z "${CHAT_ID:-}" ]]; then
        log "未配置 chat_id：请设置 OPENCLAW_ADMIN_TARGET 或写入 $TARGET_FILE"
        return 6
    fi
    token_file="/Users/suojianbin/.openclaw/secrets/telegram.bot.token"
    if [[ ! -f "$token_file" ]]; then
        log "未找到 token 文件: $token_file"
        return 4
    fi
    token=$(cat "$token_file")
    log "使用 Telegram Bot API 直接发送消息 (chat_id=$CHAT_ID) ..."
    resp=$(curl -s -X POST "https://api.telegram.org/bot${token}/sendMessage" -d chat_id="${CHAT_ID}" -d text="$message" -w "\n%{http_code}" ) || true
    status=$(echo "$resp" | tail -n1)
    if [[ "$status" == "200" ]]; then
        log "直接发送成功 (HTTP $status)"
        return 0
    else
        log "直接发送失败 (HTTP $status) resp=$(echo "$resp" | sed -n '1,1p')"
        return 5
    fi
}

push_telegram() {
    local message
    message="$1"
    if [[ -z "$message" ]]; then
        log "空消息，取消推送"
        return 1
    fi
    if [[ -z "${CHAT_ID:-}" ]]; then
        log "未配置 chat_id：请设置 OPENCLAW_ADMIN_TARGET 或写入 $TARGET_FILE"
        return 6
    fi

    if command -v openclaw >/dev/null 2>&1; then
        log "使用 openclaw 发送消息到 chat_id=$CHAT_ID..."
        if openclaw message send --channel telegram --target "$CHAT_ID" --message "$message"; then
            log "推送成功：已发送到 chat_id=$CHAT_ID"
            return 0
        else
            log "openclaw 发送失败，尝试直接使用 Bot API 回退发送"
            push_telegram_direct "$message"
            return $?
        fi
    else
        log "未找到 openclaw 命令，使用 Bot API 直接发送"
        push_telegram_direct "$message"
        return $?
    fi
}

# 主流程
log "开始抓取新闻..."
NEWS=$(collect_news 2>>"$LOG_FILE" | sed '/^$/d')
log "抓取完成，条数：$(echo "$NEWS" | wc -l)"

MSG=$(generate_message "$NEWS")
log "生成消息，准备推送..."
log "消息预览：$(echo "$MSG" | tr '\n' ' ' | cut -c1-180)..."

if push_telegram "$MSG"; then
    log "推送流程完成"
else
    log "推送流程发生错误，请检查 openclaw 通道配置和目标 @suoclawbot"
    alert "AI 资讯推送失败，请检查 /Users/suojianbin/.openclaw/workspace/logs/AI_news.log"
fi

log "记录推送时间"
echo "$(timestamp) - AI 资讯推送执行" >> "$LOG_FILE"
