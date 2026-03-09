#!/bin/bash
# fetch-url - 获取原始 HTTP 响应
# 适用于 JSON, XML, RSS, CSV, 文件等非 HTML 内容

URL="$1"

if [ -z "$URL" ]; then
    echo "Usage: fetch-url \"https://example.com\""
    exit 1
fi

# 获取原始内容
curl -sL "$URL" \
    -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" \
    -H "Accept: */*"
