#!/usr/bin/env python3
import os
import time
import json
import subprocess
from pathlib import Path

ROOT = Path('/Users/suojianbin/Documents/suojianbin/multi_agent')
TOOLS_DIR = Path.home() / '.openclaw/workspace/tools/xiaohongshu'
XHS_CLIENT = TOOLS_DIR / 'xhs_api_client.py'
AUTO_LOGIN = ROOT / 'tools' / 'xhs_auto_login.py'
MCP_BIN = TOOLS_DIR / 'xiaohongshu-mcp-darwin-arm64'
LOG = Path('/tmp/xhs_auto_login_monitor.log')
PID = Path('/tmp/xhs_auto_login_monitor.pid')

CHECK_INTERVAL = int(os.getenv('XHS_AUTO_LOGIN_INTERVAL', '300'))  # seconds
RESTART_ON_LOGIN = True


def write_log(msg):
    ts = time.strftime('%Y-%m-%dT%H:%M:%S')
    try:
        LOG.parent.mkdir(parents=True, exist_ok=True)
        with LOG.open('a', encoding='utf-8') as f:
            f.write(f"{ts} {msg}\n")
    except Exception:
        pass


def choose_python():
    venv312 = ROOT / '.venv312' / 'bin' / 'python'
    venv = ROOT / '.venv' / 'bin' / 'python'
    if venv312.exists():
        return str(venv312)
    if venv.exists():
        return str(venv)
    return '/usr/bin/python3'


def is_logged(python_bin):
    try:
        proc = subprocess.run([python_bin, str(XHS_CLIENT), 'check-login'], capture_output=True, text=True, timeout=15)
        out = proc.stdout or proc.stderr or ''
        try:
            j = json.loads(out)
            return (j.get('data') or {}).get('is_logged_in') is True
        except Exception:
            return False
    except Exception as e:
        write_log(f'check-login failed: {e}')
        return False


def run_auto_login(python_bin):
    try:
        write_log('starting auto-login helper')
        proc = subprocess.run([python_bin, str(AUTO_LOGIN)], capture_output=True, text=True, timeout=360)
        write_log('auto-login output: ' + (proc.stdout or '').strip())
        write_log('auto-login err: ' + (proc.stderr or '').strip())
        return proc.returncode == 0
    except Exception as e:
        write_log('auto-login exception: ' + str(e))
        return False


def restart_mcp():
    try:
        write_log('restarting MCP')
        subprocess.run(['pkill', '-f', str(MCP_BIN)], timeout=15)
    except Exception:
        pass
    try:
        cmd = [str(MCP_BIN), '-headless=false', '-port', ':18060']
        # start in background
        subprocess.Popen(cmd, cwd=str(TOOLS_DIR), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        write_log('MCP restarted')
    except Exception as e:
        write_log('MCP restart failed: ' + str(e))


def main():
    if PID.exists():
        try:
            old = int(PID.read_text().strip())
            write_log(f'pidfile exists, prev pid {old}')
        except Exception:
            pass
    PID.write_text(str(os.getpid()))
    python_bin = choose_python()
    write_log('auto_login_monitor started, using python: ' + python_bin)
    last_attempt = 0
    while True:
        try:
            logged = is_logged(python_bin)
            write_log('is_logged=' + str(logged))
            if not logged and time.time() - last_attempt > 60:
                last_attempt = time.time()
                ok = run_auto_login(python_bin)
                write_log('auto_login result: ' + str(ok))
                if ok and RESTART_ON_LOGIN:
                    restart_mcp()
            # sleep
        except Exception as e:
            write_log('monitor loop exception: ' + str(e))
        time.sleep(CHECK_INTERVAL)


if __name__ == '__main__':
    main()
