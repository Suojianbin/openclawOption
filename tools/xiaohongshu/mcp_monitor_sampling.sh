#!/bin/bash
OUT=/tmp/xhs_mcp_sampling.log
LOG=~/.openclaw/workspace/tools/xiaohongshu/xhs_mcp.log
echo "=== MCP sampling started $(date '+%Y-%m-%dT%H:%M:%S%z') ===" >> "$OUT"
for i in 1 2 3 4 5 6; do
  ts=$(date '+%Y-%m-%dT%H:%M:%S%z')
  echo "--- sample $i at $ts ---" >> "$OUT"
  echo "upload_failures: $(grep -c "小红书上传图片失败" "$LOG" || true)" >> "$OUT"
  echo "timeouts: $(grep -c "超时" "$LOG" || true)" >> "$OUT"
  echo "execution_context: $(grep -c "Execution context was destroyed" "$LOG" || true)" >> "$OUT"
  echo "recent_errors:" >> "$OUT"
  grep -nE "小红书上传图片失败|超时|Execution context was destroyed" "$LOG" | tail -n 20 >> "$OUT" || true
  echo "" >> "$OUT"
  if [ $i -lt 6 ]; then
    sleep 600
  fi
done
echo "=== MCP sampling finished $(date '+%Y-%m-%dT%H:%M:%S%z') ===" >> "$OUT"
