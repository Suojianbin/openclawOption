#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "Usage: $0 <title> <content> <image_abs_path> [tags_json] [schedule_at]" >&2
  echo "Example: $0 '春日穿搭' '今天分享穿搭灵感' '/Users/me/Pictures/a.jpg' '[\"穿搭\",\"春天\"]'" >&2
  exit 1
fi

TITLE="$1"
CONTENT="$2"
IMAGE_PATH="$3"
TAGS_JSON="${4:-[]}"    # e.g. ["穿搭","春天"]
SCHEDULE_AT="${5:-}"     # e.g. 2026-02-27T10:30:00+08:00

if [[ ! -f "$IMAGE_PATH" ]]; then
  echo "image not found: $IMAGE_PATH" >&2
  exit 1
fi

CMD=(python3 /Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py publish
  --title "$TITLE"
  --content "$CONTENT"
  --images "[\"$IMAGE_PATH\"]"
  --tags "$TAGS_JSON")

if [[ -n "$SCHEDULE_AT" ]]; then
  CMD+=(--schedule-at "$SCHEDULE_AT")
fi

"${CMD[@]}"
