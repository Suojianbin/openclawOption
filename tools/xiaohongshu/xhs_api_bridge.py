# Flask HTTP 服务桥接 xiaohongshu-mcp 本地命令
# 启动后可通过 HTTP POST /publish 调用本地小红书自动发文脚本
from flask import Flask, request, jsonify
import subprocess
import os
from pathlib import Path
import json
import threading
import time
from datetime import datetime, timedelta

app = Flask(__name__)
PUBLISH_LOCK = threading.Lock()

# 使用项目内的 publish_with_checks.py 来做图片预检、重试与入队
PYTHON_BIN = '/Users/suojianbin/Documents/suojianbin/multi_agent/.venv312/bin/python'
PUBLISH_CHECK_SCRIPT = '/Users/suojianbin/Documents/suojianbin/multi_agent/tools/publish_with_checks.py'
SCHEDULE_QUEUE = Path.home() / '.openclaw/workspace/tools/xiaohongshu/scheduled_publish_queue.jsonl'
SCHED_DEBUG = Path.home() / '.openclaw/workspace/tools/xiaohongshu/scheduled_publish_debug.jsonl'


def enqueue_schedule(record: dict):
    try:
        SCHEDULE_QUEUE.parent.mkdir(parents=True, exist_ok=True)
        with SCHEDULE_QUEUE.open('a', encoding='utf-8') as f:
            f.write(json.dumps(record, ensure_ascii=False) + '\n')
    except Exception as e:
        print('enqueue schedule error', e)


def scheduler_loop(poll_seconds=15):
    while True:
        if not SCHEDULE_QUEUE.exists():
            time.sleep(poll_seconds)
            continue
        records = []
        remaining = []
        with SCHEDULE_QUEUE.open('r', encoding='utf-8') as f:
            for line in f:
                try:
                    rec = json.loads(line)
                except Exception:
                    continue
                records.append(rec)
        now = datetime.now()
        for rec in records:
            try:
                run_at = datetime.fromisoformat(rec.get('schedule'))
            except Exception:
                remaining.append(rec)
                continue
            if run_at <= now:
                # execute
                cmd = [PYTHON_BIN, PUBLISH_CHECK_SCRIPT, rec['title'], rec['content'], rec['image_path']]
                try:
                    with PUBLISH_LOCK:
                        result = subprocess.run(cmd, capture_output=True, text=True, timeout=300)
                    out = {'ts': int(time.time()), 'cmd': cmd, 'returncode': result.returncode, 'stdout': result.stdout, 'stderr': result.stderr}
                except Exception as e:
                    out = {'ts': int(time.time()), 'cmd': cmd, 'error': str(e)}
                try:
                    SCHED_DEBUG.parent.mkdir(parents=True, exist_ok=True)
                    with SCHED_DEBUG.open('a', encoding='utf-8') as f:
                        f.write(json.dumps(out, ensure_ascii=False) + '\n')
                except Exception:
                    pass

                # on failure, re-enqueue with exponential backoff up to max retries
                failed = (out.get('returncode', 0) != 0) or ('error' in out)
                if failed:
                    retries = int(rec.get('retries', 0)) + 1
                    max_retries = 5
                    if retries <= max_retries:
                        delay_minutes = 5 * retries
                        next_run = (now + timedelta(minutes=delay_minutes)).isoformat()
                        rec['retries'] = retries
                        rec['schedule'] = next_run
                        remaining.append(rec)
                        try:
                            with SCHED_DEBUG.open('a', encoding='utf-8') as f:
                                f.write(json.dumps({'ts': int(time.time()), 'action': 'requeue', 'next_run': next_run, 'retries': retries, 'rec': rec}, ensure_ascii=False) + '\n')
                        except Exception:
                            pass
                    else:
                        try:
                            with SCHED_DEBUG.open('a', encoding='utf-8') as f:
                                f.write(json.dumps({'ts': int(time.time()), 'action': 'giveup', 'rec': rec}, ensure_ascii=False) + '\n')
                        except Exception:
                            pass
            else:
                remaining.append(rec)
        # rewrite remaining
        if remaining:
            tmp = SCHEDULE_QUEUE.with_suffix('.tmp')
            with tmp.open('w', encoding='utf-8') as f:
                for r in remaining:
                    f.write(json.dumps(r, ensure_ascii=False) + '\n')
            tmp.replace(SCHEDULE_QUEUE)
        else:
            try:
                SCHEDULE_QUEUE.unlink()
            except Exception:
                pass
        time.sleep(poll_seconds)


# start scheduler thread
threading.Thread(target=scheduler_loop, daemon=True).start()


@app.route('/publish', methods=['POST'])
def publish():
    # 支持 JSON 或 multipart/form-data
    data = request.get_json(silent=True)
    schedule = None
    title = None
    content = None
    image_path = None
    if data:
        # JSON body
        schedule = data.get('schedule') or data.get('schedule_at') or ''
        title = data.get('title')
        content = data.get('content')
        images = data.get('images') or []
        if images:
            # assume images are local paths on server
            image_path = images[0]
    else:
        # multipart form
        title = request.form.get('title')
        content = request.form.get('content')
        image = request.files.get('image')
        if image:
            image_path = f'/tmp/xhs_api_{os.getpid()}.jpg'
            image.save(image_path)

    if not (title and content and image_path):
        return jsonify({'success': False, 'msg': '缺少参数（title/content/image）'}), 400

    try:
        if schedule:
            # enqueue scheduled task instead of immediate execution
            rec = {'title': title, 'content': content, 'image_path': image_path, 'schedule': schedule}
            enqueue_schedule(rec)
            return jsonify({'success': True, 'scheduled': True, 'schedule': schedule})

        # If MCP is not logged in, avoid triggering login UI: enqueue instead
        try:
            chk = subprocess.run([PYTHON_BIN, '/Users/suojianbin/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py', 'check-login'], capture_output=True, text=True, timeout=10)
            try:
                chk_out = json.loads(chk.stdout or '{}')
            except Exception:
                chk_out = {}
            is_logged = (chk_out.get('data') or {}).get('is_logged_in') is True
        except Exception:
            is_logged = False

        if not is_logged:
            # schedule a near-immediate retry to avoid blocking the caller
            next_run = (datetime.now() + timedelta(seconds=30)).isoformat()
            rec = {'title': title, 'content': content, 'image_path': image_path, 'schedule': next_run, 'reason': 'not_logged_in'}
            enqueue_schedule(rec)
            return jsonify({'success': True, 'scheduled': True, 'note': 'MCP 未登录，已入队稍后重试', 'schedule': next_run})

        cmd = [PYTHON_BIN, PUBLISH_CHECK_SCRIPT, title, content, image_path]
        with PUBLISH_LOCK:
            result = subprocess.run(cmd, capture_output=True, text=True, timeout=300)
        try:
            # cleanup only files we created
            if not data and image_path.startswith('/tmp/xhs_api_'):
                Path(image_path).unlink()
        except Exception:
            pass
        if result.returncode == 0:
            # 尝试解析子进程 stdout（xhs_api_client 的 JSON 输出），并将其原样返回给调用方
            try:
                parsed = json.loads(result.stdout or '{}')
            except Exception:
                parsed = {'raw': result.stdout}
            return jsonify({'success': True, 'publish': parsed})
        else:
            # 返回错误并包含子进程的 stdout/stderr 便于排查
            out = {'success': False, 'error': result.stderr, 'output': result.stdout}
            return jsonify(out), 500
    except Exception as e:
        return jsonify({'success': False, 'msg': str(e)}), 500


if __name__ == '__main__':
    app.run(host='0.0.0.0', port=58080)
