# 用于 OpenClaw skill 的 HTTP 自动发文脚本
# 用法: python3 publish_xhs_http.py 标题 正文 图片路径
import sys
import requests

def publish(title, content, image_path):
    url = "http://127.0.0.1:58080/publish"
    with open(image_path, "rb") as img:
        files = {"image": img}
        data = {"title": title, "content": content}
        resp = requests.post(url, data=data, files=files)
        print(resp.text)

if __name__ == "__main__":
    if len(sys.argv) != 4:
        print("用法: python3 publish_xhs_http.py 标题 正文 图片路径")
        sys.exit(1)
    publish(sys.argv[1], sys.argv[2], sys.argv[3])
