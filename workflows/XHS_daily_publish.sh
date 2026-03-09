#!/bin/bash
# 小红书每日自动发布脚本 - 版本 2.0（使用 xhs-images 目录）
# 每天 09:00 执行，发布 5 篇自由主题笔记

set -euo pipefail


cd /Users/suojianbin/.openclaw/workspace
WORKFLOW_DIR="./workflows"
MEDIA_DIR="./xhs-images"
LOG_FILE="/Users/suojianbin/logs/XHS_publish.log"
COOKIES_FILE="/Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/data/cookies.json"
COOKIES_BACKUP="/Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/data/cookies.persist.json"
ALERT_SCRIPT="/Users/suojianbin/.openclaw/workspace/send_alert.py"

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

alert() {
    local msg="$1"
    if [[ -f "$ALERT_SCRIPT" ]]; then
        python3 "$ALERT_SCRIPT" "$msg" >/dev/null 2>&1 || true
    fi
}

log "=== 开始每日自动发布 ==="
log "图片目录：$MEDIA_DIR"

# 检查服务
STATUS=$(/Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/status_xhs_mcp.sh 2>&1 || true)
if [[ ! "$STATUS" =~ "running" ]]; then
    log "⚠️ 服务未运行，尝试启动..."
    /Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/start_xhs_mcp.sh
    sleep 3
fi

log "检查登录状态.。。"
LOGIN_CHECK=$(python3 "$WORKFLOW_DIR/xhs_api_client.py" check-login 2>&1 || true)
if [[ -z "$LOGIN_CHECK" ]]; then
    log "⚠️ 登录状态检查失败（空响应）"
    exit 1
fi

IS_LOGGED_IN=$(printf '%s' "$LOGIN_CHECK" | python3 -c 'import json,sys
raw=sys.stdin.read()
try:
    obj=json.loads(raw)
except Exception:
    print("false")
    raise SystemExit(0)
print("true" if ((obj.get("data") or {}).get("is_logged_in") is True) else "false")
')

if [[ "$IS_LOGGED_IN" != "true" ]]; then
    log "⚠️ 未登录，需要重新扫码"
    log "请手动执行：python3 $WORKFLOW_DIR/xhs_api_client.py save-login-qrcode"
    alert "小红书发布中止：未登录（请重新扫码）"
    exit 1
fi

log "✅ 已登录"
if [[ -s "$COOKIES_FILE" ]]; then
    cp -f "$COOKIES_FILE" "$COOKIES_BACKUP" || true
    log "已刷新登录持久化文件：$COOKIES_BACKUP"
fi

# 笔记内容数组（格式：标题|内容|图片）
NOTES=(
    "【限时特惠】自由之旅|山间微风轻拂脸庞，云朵在身边飘过，所有的束缚都已消散。每一次迈步都是自由，每一口呼吸都是解放。让心灵自由飞翔，追逐那片心中的自由之地|freedom-2.jpg"
    "山间晨光|晨光穿过林间树隙，每一片叶子都闪烁着自由的光芒。在山间漫步，感受风的呼唤，远离城市的喧嚣，寻找内心的宁静之地|freedom-4.jpg"
    "心灵之翼|当心灵的枷锁被打开，每一次呼吸都充满自由的味道。不再被定义，不再被束缚，活出最真实的自己|alpine-1.jpg"
    "云端漫步|站在悬崖边俯瞰云海，自由就在脚下。每一步都是新的起点，每一次呼吸都是与自然对话|alpine-2.jpg"
    "追逐光|追逐心中的光，不为外界所定义。在自由的路上行走，每一步都是成长，每一刻都是绽放|alpine-1.jpg"
)

log "准备发布 5 篇笔记.。。"
SUCCESS_COUNT=0
FAIL_COUNT=0

for ((i=0; i<${#NOTES[@]}; i++)); do
    # 安全解析：标题|内容|图片（避免 eval 注入）
    IFS='|' read -r TITLE CONTENT IMAGE <<< "${NOTES[$i]}"
    if [[ -z "${TITLE:-}" || -z "${CONTENT:-}" || -z "${IMAGE:-}" ]]; then
        log "⚠️ 笔记配置格式错误，跳过第 $((i+1)) 条"
        continue
    fi
    
    # 检查图片是否存在
    ABS_IMAGE="/Users/suojianbin/.openclaw/workspace/xhs-images/$IMAGE"
    if [ ! -f "$ABS_IMAGE" ]; then
        log "⚠️ 图片不存在：$IMAGE，跳过"
        continue
    fi
    
    log "发布笔记 $((i+1))/5 ..."
    
    # 发布
    if ! RESPONSE=$(XHS_CLIENT_TIMEOUT="${XHS_CLIENT_TIMEOUT:-70}" \
        XHS_CLIENT_RETRIES="${XHS_CLIENT_RETRIES:-1}" \
        python3 "$WORKFLOW_DIR/xhs_api_client.py" publish \
            --title "$TITLE" \
            --content "$CONTENT" \
            --images "[\"$ABS_IMAGE\"]" \
            --tags '["自由","治愈","旅行","风景"]' 2>&1); then
        log "❌ 笔记 $((i+1))：$TITLE 调用失败"
        log "回应：$RESPONSE"
        FAIL_COUNT=$((FAIL_COUNT + 1))
        sleep 2
        continue
    fi
    
    if echo "$RESPONSE" | grep -q "发布成功" || echo "$RESPONSE" | grep -q "success"; then
        log "✅ 笔记 $((i+1))：$TITLE 发布成功"
        echo "$RESPONSE" | jq -r '.data.feed_id' >> "$LOG_FILE" 2>/dev/null || true
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    else
        log "❌ 笔记 $((i+1))：$TITLE 发布失败"
        log "回应：$RESPONSE"
        FAIL_COUNT=$((FAIL_COUNT + 1))
    fi
    sleep 2
done

log "=== 每日发布完成 ==="
log "结果统计：成功 $SUCCESS_COUNT 篇，失败 $FAIL_COUNT 篇"
if (( FAIL_COUNT > 0 )); then
    alert "小红书自动发布完成：成功 ${SUCCESS_COUNT} 篇，失败 ${FAIL_COUNT} 篇。请查看日志 /Users/suojianbin/logs/XHS_publish.log"
fi

# 清理无效日志
rm -f "$LOG_FILE".tmp 2>/dev/null || true
