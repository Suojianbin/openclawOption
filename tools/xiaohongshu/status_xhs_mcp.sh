#!/usr/bin/env bash
set -euo pipefail
BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
PIDFILE="$BASE_DIR/xhs_mcp.pid"
URL="${XHS_MCP_URL:-http://127.0.0.1:18060/mcp}"
PORT="${XHS_MCP_PORT:-18060}"

find_port_pid() {
  lsof -nP -iTCP:"$PORT" -sTCP:LISTEN -Fp 2>/dev/null | sed -n 's/^p//p' | head -n1
}

port_pid="$(find_port_pid || true)"
if [[ -n "${port_pid:-}" ]]; then
  if [[ ! -f "$PIDFILE" ]] || [[ "$(cat "$PIDFILE" 2>/dev/null || true)" != "$port_pid" ]]; then
    echo "$port_pid" > "$PIDFILE"
  fi
fi

if [[ -f "$PIDFILE" ]]; then
  pid="$(cat "$PIDFILE" 2>/dev/null || true)"
  if [[ -n "${pid:-}" ]] && kill -0 "$pid" 2>/dev/null; then
    echo "process: running pid=$pid"
  else
    echo "process: stale pidfile"
  fi
else
  echo "process: not running"
fi

body='{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"openclaw-xhs","version":"1.0.0"}}}'
if curl -sS -m 8 -H 'Content-Type: application/json' -d "$body" "$URL" >/dev/null; then
  echo "endpoint: reachable ($URL)"
else
  echo "endpoint: unreachable ($URL)"
  exit 1
fi
