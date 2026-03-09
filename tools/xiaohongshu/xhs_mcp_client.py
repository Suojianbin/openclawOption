#!/usr/bin/env python3
import argparse
import json
import sys
import urllib.request

DEFAULT_URL = "http://127.0.0.1:18060/mcp"


def _post(url: str, payload: dict, session_id: str | None = None):
    data = json.dumps(payload).encode("utf-8")
    headers = {"Content-Type": "application/json"}
    if session_id:
        headers["Mcp-Session-Id"] = session_id
    req = urllib.request.Request(url, data=data, headers=headers, method="POST")
    with urllib.request.urlopen(req, timeout=30) as resp:
        body = resp.read().decode("utf-8")
        try:
            obj = json.loads(body)
        except Exception:
            obj = {"raw": body}
        sid = resp.headers.get("Mcp-Session-Id") or resp.headers.get("mcp-session-id")
        return obj, sid


def initialize(url: str):
    payload = {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
            "protocolVersion": "2024-11-05",
            "capabilities": {},
            "clientInfo": {"name": "openclaw-xhs", "version": "1.0.0"},
        },
    }
    obj, sid = _post(url, payload)
    return sid, obj


def notify_initialized(url: str, sid: str | None):
    payload = {
        "jsonrpc": "2.0",
        "method": "notifications/initialized",
        "params": {},
    }
    _post(url, payload, sid)


def list_tools(url: str):
    sid, init_obj = initialize(url)
    notify_initialized(url, sid)
    payload = {"jsonrpc": "2.0", "id": 2, "method": "tools/list", "params": {}}
    obj, _ = _post(url, payload, sid)
    return {"session_id": sid, "initialize": init_obj, "result": obj}


def call_tool(url: str, tool_name: str, args_obj: dict):
    sid, init_obj = initialize(url)
    notify_initialized(url, sid)
    payload = {
        "jsonrpc": "2.0",
        "id": 3,
        "method": "tools/call",
        "params": {"name": tool_name, "arguments": args_obj},
    }
    obj, _ = _post(url, payload, sid)
    return {"session_id": sid, "initialize": init_obj, "result": obj}


def main():
    parser = argparse.ArgumentParser(description="xiaohongshu-mcp JSON-RPC helper")
    parser.add_argument("--url", default=DEFAULT_URL)
    sub = parser.add_subparsers(dest="cmd", required=True)

    sub.add_parser("list-tools")

    call = sub.add_parser("call")
    call.add_argument("tool")
    call.add_argument("--args", default="{}", help="JSON object string")

    args = parser.parse_args()

    if args.cmd == "list-tools":
        out = list_tools(args.url)
    elif args.cmd == "call":
        try:
            args_obj = json.loads(args.args)
            if not isinstance(args_obj, dict):
                raise ValueError("args must be a JSON object")
        except Exception as exc:
            print(f"invalid --args JSON: {exc}", file=sys.stderr)
            return 2
        out = call_tool(args.url, args.tool, args_obj)
    else:
        return 2

    print(json.dumps(out, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
