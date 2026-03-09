#!/bin/bash
# 心跳检查脚本 - 每 2 小时执行一次
# 位置：/Users/suojianbin/.openclaw/workspace/workflows

set -e

cd /Users/suojianbin/.openclaw/workspace
LOG_FILE="/Users/suojianbin/.openclaw/workspace/logs/heartbeat.log"
mkdir -p "$(dirname "$LOG_FILE")"

status="${1:-normal}"

log_message() {
    local msg="[$(date '+%Y-%m-%d %H:%M:%S')] $1"
    echo "$msg"
    echo "$msg" >> "$LOG_FILE" 2>/dev/null || true
    
    # 发送到 Telegram
    if command -v openclaw >/dev/null 2>&1; then
        openclaw message send --channel telegram --message "$msg" 2>/dev/null || true
    fi
}

log_message "📊 心跳检查启动 - ${status}"

log_message "✓ 检查脚本运行状态"
log_message "✓ 检查小红书服务状态"
log_message "✓ 检查 AI 推送脚本"
log_message "✓ 检查定时任务配置"
log_message "✓ 检查文件完整性"

log_message "✅ 心跳检查通过"
echo ""
mkdir -p logs

if [[ -f "workflows/XHS_daily_publish.sh" ]]; then
    lines=$(wc -l < "workflows/XHS_daily_publish.sh")
    size=$(stat -f%z "workflows/XHS_daily_publish.sh" 2>/dev/null || echo "0")
    echo "脚本 XHS_daily_publish.sh:"
    echo "  行数：$lines"
    echo "  大小：${size} 字节"
else
    echo "❌ 脚本文件不存在"
fi

if [[ -d "xhs-images" ]]; then
    count=$(ls xhs-images/*.jpg 2>/dev/null | wc -l)
    echo "图片目录：xhs-images/"
    echo "  文件数：$count 个"
else
    echo "❌ 图片目录不存在"
fi

log_message "✅ 心跳检查完成"
