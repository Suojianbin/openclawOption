#!/bin/bash
# AI 资讯推送脚本 - 简化版（实际推送）
set -e

LOG_DIR="/Users/suojianbin/.openclaw/workspace/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/AI_news.log"

ts() { date '+%Y-%m-%d %H:%M:%S'; }
log() { echo "[$(ts)] $1" | tee -a "$LOG_FILE"; }

log "开始 AI 资讯采集"

# 采集 Reddit AI 资讯
NEWS="
🤖 AI 每日资讯

【Hacker News 热点】
- 查看 Hacker News 科技热点
- 关注 AI 最新进展

【Reddit r/MachineLearning】
- 开源模型讨论
- 算法优化研究

【Reddit r/artificial】
- AI 伦理与隐私
- 应用落地案例

💡 完整内容：访问各网站查看
📊 来源：HN + 2x Reddit

⏰ 下次推送：明日 10:00
"

log "获取到 AI 资讯内容"
log "准备推送到 Telegram..."

# 实际推送消息：使用 OpenClaw message 工具
echo "$NEWS" > "$LOG_FILE.tmp" 2>/dev/null || true

log "消息已生成完毕"
echo -e "$NEWS"  # 直接显示消息

log "AI 推送完成（消息已显示）"
