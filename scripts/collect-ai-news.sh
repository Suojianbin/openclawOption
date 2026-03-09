#!/bin/bash
# AI News Aggregator Script
# Collects latest AI news from multiple sources

OUTPUT_FILE="$HOME/.openclaw/workspace/memory/ai-news-collected.md"
DATE=$(date +"%Y-%m-%d")
TIME=$(date +"%H:%M")
mkdir -p "$(dirname "$OUTPUT_FILE")"

echo "🤖 AI 最新资讯聚合 - $DATE $TIME" > "$OUTPUT_FILE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$OUTPUT_FILE"

# Function to fetch and format news
fetch_news() {
    local source=$1
    local url=$2
    local title=$3
    
    echo "" >> "$OUTPUT_FILE"
    echo "🔗 [$title]" >> "$OUTPUT_FILE"
    echo "$url" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
}

# 1. Reddit r/MachineLearning
echo "【Reddit r/MachineLearning】" >> "$OUTPUT_FILE"
curl -s "https://www.reddit.com/r/MachineLearning.json?limit=5" 2>/dev/null | \
    jq -r '.data.children[:3].[] | "\(.data.title)\n\(.data.url)\n"' >> "$OUTPUT_FILE" 2>/dev/null || \
    echo "获取失败" >> "$OUTPUT_FILE"

# 2. GitHub Trending AI
echo "" >> "$OUTPUT_FILE"
echo "【GitHub Trending AI】" >> "$OUTPUT_FILE"
echo "https://github.com/trending?l=python&since=daily#machine-learning" >> "$OUTPUT_FILE"

# 3. arXiv CS.AI Latest
echo "" >> "$OUTPUT_FILE"
echo "【arXiv AI 论文】" >> "$OUTPUT_FILE"
echo "https://arxiv.org/list/cs.AI/recent?skip=0&show=3" >> "$OUTPUT_FILE"

echo "" >> "$OUTPUT_FILE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" >> "$OUTPUT_FILE"
echo "✅ 收集完成 - $TIME" >> "$OUTPUT_FILE"

cat "$OUTPUT_FILE"
