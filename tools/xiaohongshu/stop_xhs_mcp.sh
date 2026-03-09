#!/usr/bin/env bash
set -euo pipefail
BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
PIDFILE="$BASE_DIR/xhs_mcp.pid"
PORT="${XHS_MCP_PORT:-18060}"
BIN_NAME="xiaohongshu-mcp-darwin-arm64"

find_port_pid() {
  lsof -nP -iTCP:"$PORT" -sTCP:LISTEN -Fp 2>/dev/null | sed -n 's/^p//p' | head -n1
}

is_expected_process() {
  local pid="$1"
  local cmd
  cmd="$(ps -p "$pid" -o command= 2>/dev/null || true)"
  [[ "$cmd" == *"$BIN_NAME"* ]]
}

if [[ ! -f "$PIDFILE" ]]; then
  pid="$(find_port_pid || true)"
  if [[ -z "${pid:-}" ]] || ! is_expected_process "$pid"; then
    echo "not running"
    exit 0
  fi
else
  pid="$(cat "$PIDFILE" 2>/dev/null || true)"
fi

if [[ -z "${pid:-}" ]]; then
  rm -f "$PIDFILE"
  echo "not running"
  exit 0
fi

if kill -0 "$pid" 2>/dev/null; then
  kill "$pid" || true
  sleep 1
  if kill -0 "$pid" 2>/dev/null; then
    kill -9 "$pid" || true
  fi
fi
rm -f "$PIDFILE"
echo "stopped"
