#!/bin/bash
# 帛书《道德经》每日发布脚本
# - 内容源: workspace/projects/帛书道德经/道德经全篇.text
# - 节奏: 每天 5 章
# - 默认启动延迟: 10 分钟
# - 默认篇间隔: 2 分钟
# - 支持:
#   --dry-run              只预览，不实际发布，也不推进批次
#   --chunk N              指定预览/发布第 N 批（每批 5 章）
#   --start-chapter N      从指定章节开始
#   --end-chapter N        到指定章节结束
#   --start-delay-seconds  覆盖启动前等待秒数
#   --interval-seconds     覆盖每篇之间等待秒数

set -u

ROOT_DIR="/Users/suojianbin/.openclaw/workspace"
PROJECT_DIR="$ROOT_DIR/projects/帛书道德经"
CONTENT_FILE="$PROJECT_DIR/道德经全篇.text"
CHUNK_FILE="$PROJECT_DIR/.last_chunk"
PENDING_FILE="$PROJECT_DIR/.pending_chapters"
IMAGE='["/Users/suojianbin/.openclaw/workspace/projects/帛书道德经/帛书道德经封面1.jpg"]'
TAGS='["道德经","帛书版","国学经典","智慧"]'
TOTAL_CHAPTERS=81
CHAPTERS_PER_DAY=5
START_DELAY_SECONDS=600
SLEEP_SECONDS=120
# 小红书正文上限 1000；额外预留约 20 字给接口注入的话题标签
MAX_CONTENT_LENGTH=980
XHS_CLIENT=(python3 "$ROOT_DIR/tools/xiaohongshu/xhs_api_client.py")

DRY_RUN=0
OVERRIDE_CHUNK=""
OVERRIDE_START_CHAPTER=""
OVERRIDE_END_CHAPTER=""

usage() {
    cat <<'EOF'
用法:
  bash workspace/workflows/XHS_daojing_daily.sh
  bash workspace/workflows/XHS_daojing_daily.sh --dry-run
  bash workspace/workflows/XHS_daojing_daily.sh --dry-run --chunk 1
  bash workspace/workflows/XHS_daojing_daily.sh --start-chapter 2 --end-chapter 5

参数:
  --dry-run                只预览当前批次内容，不实际发布
  --chunk N                指定批次号（每批 5 章）
  --start-chapter N        从指定章节开始
  --end-chapter N          到指定章节结束
  --start-delay-seconds N  启动前先等待 N 秒
  --interval-seconds N     每篇之间等待 N 秒
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run)
            DRY_RUN=1
            ;;
        --chunk)
            shift
            if [ $# -eq 0 ] || ! [[ "$1" =~ ^[0-9]+$ ]] || [ "$1" -le 0 ]; then
                echo "❌ --chunk 需要一个大于 0 的整数"
                exit 1
            fi
            OVERRIDE_CHUNK="$1"
            ;;
        --start-chapter)
            shift
            if [ $# -eq 0 ] || ! [[ "$1" =~ ^[0-9]+$ ]] || [ "$1" -le 0 ]; then
                echo "❌ --start-chapter 需要一个大于 0 的整数"
                exit 1
            fi
            OVERRIDE_START_CHAPTER="$1"
            ;;
        --end-chapter)
            shift
            if [ $# -eq 0 ] || ! [[ "$1" =~ ^[0-9]+$ ]] || [ "$1" -le 0 ]; then
                echo "❌ --end-chapter 需要一个大于 0 的整数"
                exit 1
            fi
            OVERRIDE_END_CHAPTER="$1"
            ;;
        --start-delay-seconds)
            shift
            if [ $# -eq 0 ] || ! [[ "$1" =~ ^[0-9]+$ ]]; then
                echo "❌ --start-delay-seconds 需要一个不小于 0 的整数"
                exit 1
            fi
            START_DELAY_SECONDS="$1"
            ;;
        --interval-seconds)
            shift
            if [ $# -eq 0 ] || ! [[ "$1" =~ ^[0-9]+$ ]]; then
                echo "❌ --interval-seconds 需要一个不小于 0 的整数"
                exit 1
            fi
            SLEEP_SECONDS="$1"
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "❌ 未知参数: $1"
            usage
            exit 1
            ;;
    esac
    shift
done

if [ ! -f "$CONTENT_FILE" ]; then
    echo "❌ 未找到内容文件: $CONTENT_FILE"
    exit 1
fi

if [ ! -x "${XHS_CLIENT[0]}" ] && ! command -v "${XHS_CLIENT[0]}" >/dev/null 2>&1; then
    echo "❌ 未找到 Python 解释器: ${XHS_CLIENT[0]}"
    exit 1
fi

if [ -n "$OVERRIDE_CHUNK" ] && [ -n "$OVERRIDE_START_CHAPTER" ]; then
    echo "❌ --chunk 和 --start-chapter 不能同时使用"
    exit 1
fi

if [ -n "$OVERRIDE_START_CHAPTER" ]; then
    START_CHAPTER="$OVERRIDE_START_CHAPTER"
    if [ -n "$OVERRIDE_END_CHAPTER" ]; then
        END_CHAPTER="$OVERRIDE_END_CHAPTER"
    else
        local_chunk=$(( (START_CHAPTER - 1) / CHAPTERS_PER_DAY + 1 ))
        END_CHAPTER=$(( local_chunk * CHAPTERS_PER_DAY ))
    fi
    CHUNK=$(( (START_CHAPTER - 1) / CHAPTERS_PER_DAY + 1 ))
elif [ -n "$OVERRIDE_CHUNK" ]; then
    CHUNK="$OVERRIDE_CHUNK"
    START_CHAPTER=$(( (CHUNK - 1) * CHAPTERS_PER_DAY + 1 ))
    END_CHAPTER=$(( CHUNK * CHAPTERS_PER_DAY ))
elif [ -f "$CHUNK_FILE" ]; then
    CHUNK=$(( $(cat "$CHUNK_FILE") + 1 ))
    START_CHAPTER=$(( (CHUNK - 1) * CHAPTERS_PER_DAY + 1 ))
    END_CHAPTER=$(( CHUNK * CHAPTERS_PER_DAY ))
else
    CHUNK=1
    START_CHAPTER=1
    END_CHAPTER=$CHAPTERS_PER_DAY
fi

if [ "$END_CHAPTER" -gt "$TOTAL_CHAPTERS" ]; then
    END_CHAPTER="$TOTAL_CHAPTERS"
fi

if [ "$START_CHAPTER" -gt "$TOTAL_CHAPTERS" ] || [ "$END_CHAPTER" -lt "$START_CHAPTER" ]; then
    echo "❌ 章节范围无效：${START_CHAPTER}-${END_CHAPTER}"
    exit 1
fi

CHAPTER_LIST=""
USING_PENDING=0
if [ -z "$OVERRIDE_CHUNK" ] && [ -z "$OVERRIDE_START_CHAPTER" ] && [ -f "$PENDING_FILE" ] && [ -s "$PENDING_FILE" ]; then
    CHAPTER_LIST=$(tr '\n' ' ' < "$PENDING_FILE" | xargs)
    if [ -n "$CHAPTER_LIST" ]; then
        USING_PENDING=1
        START_CHAPTER=$(printf '%s\n' "$CHAPTER_LIST" | awk '{print $1}')
        END_CHAPTER=$(printf '%s\n' "$CHAPTER_LIST" | awk '{print $NF}')
    fi
fi

if [ "$START_CHAPTER" -gt "$TOTAL_CHAPTERS" ]; then
    echo "✅ 帛书《道德经》已全部发布完成（$TOTAL_CHAPTERS 章）"
    exit 0
fi

publish_result_ok() {
    printf '%s' "$1" | python3 -c '
import json, sys
raw = sys.stdin.read().strip()
if not raw:
    raise SystemExit(1)
try:
    payload = json.loads(raw)
except Exception:
    raise SystemExit(1)
if payload.get("error") is True:
    raise SystemExit(1)
if payload.get("success") is not True:
    raise SystemExit(1)
status = ((payload.get("data") or {}).get("status") or "").strip()
if status and status not in {"发布完成", "发布成功"}:
    raise SystemExit(1)
'
}

extract_chapter_files() {
    local chapter="$1"
    local output_dir="$2"

    python3 - "$CONTENT_FILE" "$chapter" "$output_dir" "$MAX_CONTENT_LENGTH" <<'PY'
import pathlib
import re
import sys

content_path = pathlib.Path(sys.argv[1])
chapter_index = int(sys.argv[2])
output_dir = pathlib.Path(sys.argv[3])
max_length = int(sys.argv[4])
text = content_path.read_text(encoding="utf-8")

chapter_pattern = re.compile(r"^第[一二三四五六七八九十百零〇]+章：\s*$", re.M)
chapter_matches = list(chapter_pattern.finditer(text))
if not chapter_matches:
    raise SystemExit("未解析到任何章节标题")

if chapter_index < 1 or chapter_index > len(chapter_matches):
    raise SystemExit(f"章节超出范围: {chapter_index}")

current = chapter_matches[chapter_index - 1]
next_start = chapter_matches[chapter_index].start() if chapter_index < len(chapter_matches) else len(text)
heading = current.group(0).strip().rstrip("：")
section = text[current.end():next_start].strip()

block_pattern = re.compile(r"^(帛书版|传世版|版本重大差异|直译)：\s*$", re.M)
blocks = list(block_pattern.finditer(section))
parts = {}
for i, match in enumerate(blocks):
    label = match.group(1)
    start = match.end()
    end = blocks[i + 1].start() if i + 1 < len(blocks) else len(section)
    parts[label] = section[start:end].strip()

original = parts.get("帛书版", "")
translation = parts.get("直译", "")
difference = parts.get("版本重大差异", "")
if not original or not translation:
    raise SystemExit(f"{heading} 缺少“帛书版”或“直译”内容")

title = f"帛书《道德经》{heading}"
def render_sections(sections):
    rendered = []
    for label, body in sections:
        body = body.strip()
        if body:
            rendered.append(f"{label}\n\n{body}")
    return "\n\n".join(rendered)

def boundary_rank(ch: str) -> int:
    if ch in "\n。！？；":
        return 0
    if ch in "，、：）》」”":
        return 1
    return 2

def choose_split_index(text: str, build_up, build_down):
    valid = []
    for index in range(1, len(text)):
        up_text = build_up(text[:index].rstrip())
        down_text = build_down(text[index:].lstrip())
        if not up_text or not down_text:
            continue
        if len(up_text) <= max_length and len(down_text) <= max_length:
            valid.append((
                boundary_rank(text[index - 1]),
                abs(len(up_text) - len(down_text)),
                abs(index - len(text) // 2),
                index,
            ))
    if not valid:
        return None
    valid.sort()
    return valid[0][3]

def build_single_post():
    sections = [
        ("【帛书版】", original),
        ("【直译】", translation),
    ]
    if difference:
        sections.append(("【版本重大差异】", difference))
    return render_sections(sections)

parts = []
full_content = build_single_post()
if len(full_content) <= max_length:
    parts.append((title, full_content, ""))
else:
    diff_split_index = None
    if difference:
        build_up = lambda diff_prefix: render_sections([
            ("【帛书版】", original),
            ("【直译】", translation),
            ("【版本重大差异（上）】", diff_prefix),
        ])
        build_down = lambda diff_suffix: render_sections([
            ("【版本重大差异（下）】", diff_suffix),
        ])
        diff_split_index = choose_split_index(difference, build_up, build_down)
        if diff_split_index is not None:
            parts.append((f"{title}（上）", build_up(difference[:diff_split_index].rstrip()), "上"))
            parts.append((f"{title}（下）", build_down(difference[diff_split_index:].lstrip()), "下"))

    if not parts:
        generic_split_index = choose_split_index(
            full_content,
            lambda prefix: prefix.rstrip(),
            lambda suffix: suffix.lstrip(),
        )
        if generic_split_index is None:
            raise SystemExit(f"{heading} 无法拆分为上下两篇：{len(full_content)} > {max_length}")
        parts.append((f"{title}（上）", full_content[:generic_split_index].rstrip(), "上"))
        parts.append((f"{title}（下）", full_content[generic_split_index:].lstrip(), "下"))

for idx, (_, content, _) in enumerate(parts, start=1):
    if len(content) > max_length:
        raise SystemExit(f"{heading} 第{idx}篇正文仍超长：{len(content)} > {max_length}")

(output_dir / "heading.txt").write_text(heading, encoding="utf-8")
(output_dir / "part_count.txt").write_text(str(len(parts)), encoding="utf-8")
for idx, (part_title, content, suffix) in enumerate(parts, start=1):
    (output_dir / f"part_{idx}_title.txt").write_text(part_title, encoding="utf-8")
    (output_dir / f"part_{idx}_content.txt").write_text(content, encoding="utf-8")
    (output_dir / f"part_{idx}_length.txt").write_text(str(len(content)), encoding="utf-8")
    (output_dir / f"part_{idx}_suffix.txt").write_text(suffix, encoding="utf-8")
PY
}

publish_post() {
    local title="$1"
    local content="$2"

    if [ "$DRY_RUN" -eq 1 ]; then
        echo "----- 预览开始 -----"
        echo "标题: $title"
        echo "$content"
        echo "----- 预览结束 -----"
        return 0
    fi

    local result
    result=$("${XHS_CLIENT[@]}" publish \
        --title "$title" \
        --content "$content" \
        --images "$IMAGE" \
        --tags "$TAGS" 2>&1)
    local exit_code=$?

    if [ "$exit_code" -eq 0 ] && publish_result_ok "$result"; then
        echo "✅ ${title} 发布成功"
    else
        echo "❌ ${title} 发布失败：$(echo "$result" | sed -n '1,8p' | tr '\n' ' ')"
        return 1
    fi

    sleep "$SLEEP_SECONDS"
    return 0
}

publish_chapter() {
    local chapter="$1"
    local temp_dir
    temp_dir=$(mktemp -d)

    if ! extract_chapter_files "$chapter" "$temp_dir"; then
        rm -rf "$temp_dir"
        echo "❌ 第${chapter}章解析失败"
        return 1
    fi

    local heading
    local part_count
    heading=$(cat "$temp_dir/heading.txt")
    part_count=$(cat "$temp_dir/part_count.txt")

    echo "📝 处理第${chapter}章: $heading"
    if [ "$part_count" -gt 1 ]; then
        echo "✂️ 第${chapter}章超出单篇限制，自动拆为上下两篇"
    fi

    local idx
    for idx in $(seq 1 "$part_count"); do
        local title
        local content
        local suffix
        local content_length
        title=$(cat "$temp_dir/part_${idx}_title.txt")
        content=$(cat "$temp_dir/part_${idx}_content.txt")
        suffix=$(cat "$temp_dir/part_${idx}_suffix.txt")
        content_length=$(cat "$temp_dir/part_${idx}_length.txt")

        if [ -n "$suffix" ]; then
            echo "   ↳ 第${chapter}章（${suffix}） ${content_length}/${MAX_CONTENT_LENGTH}"
        else
            echo "   ↳ 第${chapter}章 ${content_length}/${MAX_CONTENT_LENGTH}"
        fi

        if ! publish_post "$title" "$content"; then
            rm -rf "$temp_dir"
            return 1
        fi
    done

    rm -rf "$temp_dir"
    return 0
}

if [ "$USING_PENDING" -eq 1 ]; then
    echo "📚 准备补发待处理章节（第${START_CHAPTER}-${END_CHAPTER}章）: $CHAPTER_LIST"
else
    echo "📚 准备处理第 $CHUNK 批（第${START_CHAPTER}-${END_CHAPTER}章）"
fi
if [ "$DRY_RUN" -eq 1 ]; then
    echo "🔍 当前为预览模式，不会实际发布，也不会更新批次记录"
elif [ "$START_DELAY_SECONDS" -gt 0 ]; then
    echo "⏰ 启动前等待 $START_DELAY_SECONDS 秒"
    sleep "$START_DELAY_SECONDS"
fi

fail_count=0
FAILED_CHAPTERS=""
if [ -n "$CHAPTER_LIST" ]; then
    CHAPTER_ITER="$CHAPTER_LIST"
else
    CHAPTER_ITER=$(seq "$START_CHAPTER" "$END_CHAPTER")
fi

for chapter in $CHAPTER_ITER; do
    if ! publish_chapter "$chapter"; then
        fail_count=$((fail_count + 1))
        FAILED_CHAPTERS="${FAILED_CHAPTERS}${FAILED_CHAPTERS:+ }$chapter"
    fi
done

if [ "$DRY_RUN" -eq 0 ]; then
    if [ "$fail_count" -gt 0 ]; then
        printf '%s\n' $FAILED_CHAPTERS > "$PENDING_FILE"
    else
        rm -f "$PENDING_FILE"
        if [ "$USING_PENDING" -eq 0 ] && { [ "$END_CHAPTER" -eq "$TOTAL_CHAPTERS" ] || [ $(( END_CHAPTER % CHAPTERS_PER_DAY )) -eq 0 ]; }; then
            echo "$CHUNK" > "$CHUNK_FILE"
        fi
    fi
fi

echo ""
echo "✅ 第 $CHUNK 批处理结束（第${START_CHAPTER}-${END_CHAPTER}章）"
echo "📊 进度：$END_CHAPTER / $TOTAL_CHAPTERS 章"
if [ "$fail_count" -gt 0 ]; then
    echo "⚠️ 失败章节数：$fail_count"
    exit 1
fi
