#!/usr/bin/env python3
import argparse
import base64
import json
import sys
import urllib.parse
import urllib.request
import os
import time

BASE_URL = "http://127.0.0.1:18060"


def request(method: str, url: str, body: dict | None = None):
    import socket
    data = None
    headers = {}
    if body is not None:
        data = json.dumps(body).encode("utf-8")
        headers["Content-Type"] = "application/json"
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    timeout = int(os.getenv('XHS_CLIENT_TIMEOUT', '90'))
    max_retries = int(os.getenv('XHS_CLIENT_RETRIES', '3'))
    backoff_base = float(os.getenv('XHS_CLIENT_BACKOFF', '1'))

    last_exc = None
    for attempt in range(1, max_retries + 1):
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                text = resp.read().decode("utf-8")
                try:
                    return json.loads(text)
                except Exception:
                    return {"raw": text}
        except Exception as e:
            last_exc = e
            # if last attempt, break and propagate
            if attempt == max_retries:
                break
            sleep_for = backoff_base * (2 ** (attempt - 1))
            try:
                # be friendly in logs if stdout is available
                print(f"request to {url} failed (attempt {attempt}/{max_retries}): {e}; retrying in {sleep_for}s", file=sys.stderr)
            except Exception:
                pass
            try:
                time.sleep(sleep_for)
            except Exception:
                pass

    # final failure
    err_msg = str(last_exc) if last_exc is not None else "unknown error"
    return {"error": True, "message": err_msg}


def main():
    parser = argparse.ArgumentParser(description="xiaohongshu API helper")
    parser.add_argument("--base-url", default=BASE_URL)
    sub = parser.add_subparsers(dest="cmd", required=True)

    sub.add_parser("health")
    sub.add_parser("check-login")
    sub.add_parser("get-login-qrcode")
    save_qr = sub.add_parser("save-login-qrcode")
    save_qr.add_argument("--out", default="/Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/data/login_qrcode.png")
    sub.add_parser("list-feeds")

    search = sub.add_parser("search")
    search.add_argument("keyword")

    publish = sub.add_parser("publish")
    publish.add_argument("--title", required=True)
    publish.add_argument("--content", required=True)
    publish.add_argument("--images", required=True, help="JSON array string")
    publish.add_argument("--tags", default="[]", help="JSON array string")
    publish.add_argument("--schedule-at", default="")

    video = sub.add_parser("publish-video")
    video.add_argument("--title", required=True)
    video.add_argument("--content", required=True)
    video.add_argument("--video", required=True)
    video.add_argument("--tags", default="[]", help="JSON array string")
    video.add_argument("--schedule-at", default="")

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
        with open(args.out, "wb") as f:
            f.write(binary)
        out["saved_to"] = args.out
    elif args.cmd == "list-feeds":
        out = request("GET", f"{base}/api/v1/feeds/list")
    elif args.cmd == "search":
        query = urllib.parse.urlencode({"keyword": args.keyword})
        out = request("GET", f"{base}/api/v1/feeds/search?{query}")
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
        # 如果发布成功，尝试按标题搜索以获取 feed id 和 xsecToken，便于上游确认已上架
        try:
            if (isinstance(out, dict) and out.get("success") and ((out.get("data") or {}).get("status") in ("发布完成", "发布成功", None))):
                query = urllib.parse.urlencode({"keyword": args.title})
                s = request("GET", f"{base}/api/v1/feeds/search?{query}")
                feeds = ((s or {}).get("data") or {}).get("feeds") or []
                if feeds:
                    first = feeds[0]
                    out.setdefault("data", {})["feed_id"] = first.get("id")
                    out.setdefault("data", {})["xsec_token"] = first.get("xsecToken")
        except Exception:
            pass
    elif args.cmd == "publish-video":
        tags = json.loads(args.tags)
        out = request("POST", f"{base}/api/v1/publish_video", {
            "title": args.title,
            "content": args.content,
            "video": args.video,
            "tags": tags,
            "schedule_at": args.schedule_at,
        })
        # 同样在视频发布成功后尝试检索 feed id
        try:
            if (isinstance(out, dict) and out.get("success") and ((out.get("data") or {}).get("status") in ("发布完成", "发布成功", None))):
                query = urllib.parse.urlencode({"keyword": args.title})
                s = request("GET", f"{base}/api/v1/feeds/search?{query}")
                feeds = ((s or {}).get("data") or {}).get("feeds") or []
                if feeds:
                    first = feeds[0]
                    out.setdefault("data", {})["feed_id"] = first.get("id")
                    out.setdefault("data", {})["xsec_token"] = first.get("xsecToken")
        except Exception:
            pass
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
    raise SystemExit(main())
