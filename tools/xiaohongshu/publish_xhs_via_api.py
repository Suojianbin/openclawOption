# OpenClaw skill: 通过 HTTP API 发布小红书图文
# 适用于无本地命令权限的环境
import requests
import sys
import os


def publish_xiaohongshu(title, content, image_path):
    # 修正为 MCP 当前 API
    url = os.getenv('XHS_API_URL', 'http://127.0.0.1:18060/api/v1/publish')
    try:
        with open(image_path, 'rb') as f:
            files = {'image': f}
            data = {'title': title, 'content': content}
            resp = requests.post(url, data=data, files=files, timeout=180)
            print(resp.text)
    except Exception as e:
        print('error', e)

if __name__ == "__main__":
    if len(sys.argv) != 4:
        print("用法: python3 publish_xhs_via_api.py 标题 正文 图片路径")
        sys.exit(1)
    publish_xiaohongshu(sys.argv[1], sys.argv[2], sys.argv[3])
