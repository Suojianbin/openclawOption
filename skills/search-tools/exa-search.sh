#!/bin/bash
# exa-search - Exa AI Search API 白嫖工具
# 5 QPS 免 Key (可选 API Key: https://dashboard.exa.ai/api-keys)

QUERY="$1"

if [ -z "$QUERY" ]; then
    echo "Usage: exa-search \"your query\""
    exit 1
fi

BASE_URL="https://api.exa.ai/search"
API_KEY="${EXA_API_KEY:-}"

# 构建请求
if [ -n "$API_KEY" ]; then
    curl -s -X POST "$BASE_URL" \
        -H "Content-Type: application/json" \
        -H "Accept: application/json" \
        -H "x-api-key: $API_KEY" \
        -d "{\"query\": \"$QUERY\", \"useAutoprompt\": true, \"numResults\": 10}"
else
    curl -s -X POST "$BASE_URL" \
        -H "Content-Type: application/json" \
        -H "Accept: application/json" \
        -d "{\"query\": \"$QUERY\", \"useAutoprompt\": true, \"numResults\": 10}"
fi