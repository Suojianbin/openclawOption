#!/usr/bin/env python3
"""小红书 API 客户端 - 简化版，用于发布"""

import argparse
import base64
import json
import sys
import urllib.parse
import urllib.request
import os
import time

BASE_URL = "http://127.0.0.1:18060"

def request(method: str, url: str, body: dict = None):
    data = None
    headers = {"Content-Type": "application/json"}
    if body:
        data = json.dumps(body).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    timeout = int(os.getenv("XHS_CLIENT_TIMEOUT", "90"))
    max_retries = max(1, int(os.getenv("XHS_CLIENT_RETRIES", "3")))
    backoff = float(os.getenv("XHS_CLIENT_BACKOFF", "1"))
    last_err = "unknown error"
    for attempt in range(1, max_retries + 1):
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                text = resp.read().decode("utf-8")
                return json.loads(text)
        except Exception as e:
            last_err = str(e)
            import time
            if attempt == max_retries:
                break
            time.sleep(backoff * (2 ** (attempt - 1)))
    return {"error": True, "message": last_err}

def main():
    parser = argparse.ArgumentParser(description="Xiaohongshu API Helper")
    parser.add_argument("--base-url", default=BASE_URL)
    sub = parser.add_subparsers(dest="cmd", required=True)
    
    sub.add_parser("health")
    sub.add_parser("check-login")
    
    qr = sub.add_parser("get-login-qrcode")
    save = sub.add_parser("save-login-qrcode")
    
    search = sub.add_parser("search")
    search.add_argument("keyword")
    
    publish = sub.add_parser("publish")
    publish.add_argument("--title", required=True)
    publish.add_argument("--content", required=True)
    publish.add_argument("--images", required=True)
    publish.add_argument("--tags", default="[]")
    publish.add_argument("--schedule-at", default="")
    
    video = sub.add_parser("publish-video")
    video.add_argument("--title", required=True)
    video.add_argument("--content", required=True)
    video.add_argument("--video", required=True)
    video.add_argument("--tags", default="[]")
    
    detail = sub.add_parser("feed-detail")
    detail.add_argument("--feed-id", required=True)
    detail.add_argument("--xsec-token", required=True)
    
    comment = sub.add_parser("post-comment")
    comment.add_argument("--feed-id", required=True)
    comment.add_argument("--xsec-token", required=True)
    comment.add_argument("--content", required=True)
    
    profile = sub.add_parser("user-profile")
    profile.add_argument("--user-id", required=True)
    profile.add_argument("--xsec-token", required=True)
    
    args = parser.parse_args()
    base = args.base_url.rstrip("/")
    
    if args.cmd == "health":
        out = request("GET", f"{base}/health")
    elif args.cmd == "check-login":
        out = request("GET", f"{base}/api/v1/login/status")
    elif args.cmd == "get-login-qrcode":
        out = request("GET", f"{base}/api/v1/login/qrcode")
    elif args.cmd == "save-login-qrcode":
        out = request("GET", f"{base}/api/v1/login/qrcode")
        img = (((out or {}).get("data") or {}).get("img") or "")
        if "," not in img:
            raise SystemExit("qrcode image not found in response")
        encoded = img.split(",", 1)[1]
        binary = base64.b64decode(encoded)
        out_file = "/Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/data/login_qrcode.png"
        with open(out_file, "wb") as f:
            f.write(binary)
        out["saved_to"] = out_file
    elif args.cmd == "publish":
        images = json.loads(args.images)
        tags = json.loads(args.tags)
        out = request("POST", f"{base}/api/v1/publish", {
            "title": args.title,
            "content": args.content,
            "images": images,
            "tags": tags,
            "schedule_at": args.schedule_at,
        })
        if out and out.get("success"):
            s = request("GET", f"{base}/api/v1/feeds/search?keyword={args.title}")
            feeds = (s or {}).get("data", {}).get("feeds", [])
            if feeds:
                out.setdefault("data", {})["feed_id"] = feeds[0].get("id")
                out.setdefault("data", {})["xsec_token"] = feeds[0].get("xsecToken")
    elif args.cmd == "publish-video":
        tags = json.loads(args.tags)
        out = request("POST", f"{base}/api/v1/publish_video", {
            "title": args.title,
            "content": args.content,
            "video": args.video,
            "tags": tags,
        })
        if out and out.get("success"):
            s = request("GET", f"{base}/api/v1/feeds/search?keyword={args.title}")
            feeds = (s or {}).get("data", {}).get("feeds", [])
            if feeds:
                out.setdefault("data", {})["feed_id"] = feeds[0].get("id")
                out.setdefault("data", {})["xsec_token"] = feeds[0].get("xsecToken")
    elif args.cmd == "search":
        query = urllib.parse.urlencode({"keyword": args.keyword})
        out = request("GET", f"{base}/api/v1/feeds/search?{query}")
    elif args.cmd == "feed-detail":
        out = request("POST", f"{base}/api/v1/feeds/detail", {
            "feed_id": args.feed_id,
            "xsec_token": args.xsec_token,
        })
    elif args.cmd == "post-comment":
        out = request("POST", f"{base}/api/v1/feeds/comment", {
            "feed_id": args.feed_id,
            "xsec_token": args.xsec_token,
            "content": args.content,
        })
    elif args.cmd == "user-profile":
        out = request("POST", f"{base}/api/v1/user/profile", {
            "user_id": args.user_id,
            "xsec_token": args.xsec_token,
        })
    else:
        return 2
    print(json.dumps(out, ensure_ascii=False, indent=2))
    return 0

if __name__ == "__main__":
    sys.exit(main())
