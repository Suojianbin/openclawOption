---
name: xiaohongshu
description: Use xiaohongshu-mcp to check login, search feeds, and publish posts/videos to Xiaohongshu through local MCP HTTP endpoint.
---

# xiaohongshu Skill

Use this skill when the user asks to publish, schedule, search, or operate Xiaohongshu posts.

## Execution policy

- Always execute commands directly with the `exec` tool when user asks for checks or publishing.
- Do not reply with "run this command yourself" if local scripts are available.
- If a command fails, return the error and the immediate fix command in the same reply.

## Runtime

- Service endpoint: `http://127.0.0.1:18060`
- Startup script: `~/.openclaw/workspace/tools/xiaohongshu/start_xhs_mcp.sh`
- Status script: `~/.openclaw/workspace/tools/xiaohongshu/status_xhs_mcp.sh`
- Stop script: `~/.openclaw/workspace/tools/xiaohongshu/stop_xhs_mcp.sh`
- API caller: `python3 ~/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py`

## Required flow

1. Ensure service is running:

```bash
~/.openclaw/workspace/tools/xiaohongshu/start_xhs_mcp.sh
~/.openclaw/workspace/tools/xiaohongshu/status_xhs_mcp.sh
```

2. Check login status before publish:

```bash
python3 ~/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py check-login
```

3. If not logged in, get QR code:

```bash
python3 ~/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py get-login-qrcode
python3 ~/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py save-login-qrcode
```

4. Publish/search examples:

```bash
python3 ~/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py publish --title "春日穿搭" --content "今日春日灵感" --images '["/absolute/path/a.jpg"]' --tags '["穿搭","春天"]'

~/.openclaw/workspace/tools/xiaohongshu/publish_image_post.sh "春日穿搭" "今日春日灵感" "/absolute/path/a.jpg" '["穿搭","春天"]'

python3 ~/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py publish-video --title "Vlog" --content "今天的记录" --video "/absolute/path/a.mp4" --tags '["vlog"]'

python3 ~/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py search "美食"
```

## Notes

- Keep title within Xiaohongshu limits.
- Use absolute local file paths for media whenever possible.
- Do not run multiple web logins for the same Xiaohongshu account at the same time.
