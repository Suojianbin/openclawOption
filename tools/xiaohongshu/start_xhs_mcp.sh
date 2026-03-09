#!/usr/bin/env bash
set -euo pipefail
BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
BIN="$BASE_DIR/xiaohongshu-mcp-darwin-arm64"
PIDFILE="$BASE_DIR/xhs_mcp.pid"
LOGFILE="$BASE_DIR/xhs_mcp.log"
COOKIES_FILE="$BASE_DIR/data/cookies.json"
COOKIES_BACKUP="$BASE_DIR/data/cookies.persist.json"
HEADLESS_MODE="${XHS_MCP_HEADLESS:-true}"
PORT="${XHS_MCP_PORT:-18060}"
HEALTH_URL="${XHS_MCP_HEALTH_URL:-http://127.0.0.1:${PORT}/health}"
export COOKIES_PATH="$COOKIES_FILE"

find_port_pid() {
  lsof -nP -iTCP:"$PORT" -sTCP:LISTEN -Fp 2>/dev/null | sed -n 's/^p//p' | head -n1
}

health_ok() {
  curl -fsS -m 5 "$HEALTH_URL" >/dev/null 2>&1
}

if [[ ! -x "$BIN" ]]; then
  echo "missing binary: $BIN" >&2
  exit 1
fi

mkdir -p "$BASE_DIR/data"
if [[ -f "$COOKIES_BACKUP" ]]; then
  # Recover login cookies if current file is missing/empty.
  if [[ ! -s "$COOKIES_FILE" || "$(wc -c < "$COOKIES_FILE" 2>/dev/null || echo 0)" -lt 100 ]]; then
    cp -f "$COOKIES_BACKUP" "$COOKIES_FILE"
    echo "restored cookies from backup"
  fi
fi

if [[ -f "$PIDFILE" ]]; then
  pid="$(cat "$PIDFILE" 2>/dev/null || true)"
  if [[ -n "${pid:-}" ]] && kill -0 "$pid" 2>/dev/null; then
    echo "already running pid=$pid"
    exit 0
  fi
  rm -f "$PIDFILE"
fi

port_pid="$(find_port_pid || true)"
if [[ -n "${port_pid:-}" ]]; then
  if health_ok; then
    echo "$port_pid" > "$PIDFILE"
    echo "already running pid=$port_pid (detected from port $PORT)"
    exit 0
  fi
  echo "port $PORT already in use by pid=$port_pid; refusing to start duplicate service" >&2
  exit 1
fi

nohup "$BIN" -headless="$HEADLESS_MODE" -port ":$PORT" >>"$LOGFILE" 2>&1 &
echo $! > "$PIDFILE"
pid="$(cat "$PIDFILE" 2>/dev/null || true)"

for _ in $(seq 1 10); do
  if [[ -n "${pid:-}" ]] && kill -0 "$pid" 2>/dev/null && health_ok; then
    echo "started pid=$pid"
    exit 0
  fi
  if [[ -n "${pid:-}" ]] && ! kill -0 "$pid" 2>/dev/null; then
    break
  fi
  sleep 1
done

echo "start failed, see log: $LOGFILE" >&2
exit 1
