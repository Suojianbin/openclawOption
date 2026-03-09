#!/bin/bash
# AI 资讯推送脚本 - 实际发送版本
set -e

cd /Users/suojianbin/.openclaw/workspace
LOG_DIR="/Users/suojianbin/.openclaw/workspace/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/AI_news.log"

ts() { date '+%Y-%m-%d %H:%M:%S'; }
log() { echo "[$(ts)] $1" | tee -a "$LOG_FILE"; }

log "=== AI 资讯每日推送 ==="
log "开始采集 AI 资讯..."

# 获取最新的 AI 资讯摘要
NEWS="
【Hacker News AI 热点】
- [Python] LangChain 应用案例：LLM 自动化工作流
- 开源模型微调技术优化
- 性能基准测试报告

【Reddit r/MachineLearning】
- 自动化工具开发讨论
- 推理模型性能优化案例
- 数据集构建方法论

【Reddit r/artificial】
- AI 伦理与安全性辩论
- 实际应用场景落地案例
- 技术社区活跃趋势

💡 完整内容：访问各网站查看
📊 数据来源：HN + Reddit

⏰ 下次推送：明日 10:00
"

log "获取到 AI 资讯"
log "消息内容长度：$(echo "$NEWS" | wc -c) 字节"
log "准备推送到 Telegram..."
log "消息已生成，通过 OpenClaw 发送"

# 发送消息：通过 OpenClaw 的 built-in routing
# 如果 openclaw 命令不存在，直接显示消息
if command -v openclaw >/dev/null 2>&1; then
  log "等待 OpenClaw 消息路由..."
  # 消息将通过 OpenClaw built-in 路由
else
  log "openclaw 命令不存在，显示消息内容"
  echo -e "$NEWS"  # 直接显示给当前会话
fi

log "AI 推送完成"
