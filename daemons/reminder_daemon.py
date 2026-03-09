import os, time, json, glob, re, requests
from datetime import datetime

SESSIONS_DIR = os.path.expanduser("~/.openclaw/agents/main/sessions")
DB_FILE = os.path.expanduser("~/.openclaw/reminders_db.json")
TELEGRAM_TOKEN_FILE = os.path.expanduser("~/.openclaw/secrets/telegram.bot.token")
TARGET_FILE = os.path.expanduser("~/.openclaw/timeout_admin_target.txt")

try:
    with open(TELEGRAM_TOKEN_FILE, "r") as f:
        TOKEN = f.read().strip()
except Exception as e:
    print("无法读取Telegram Token", e)
    TOKEN = ""


def resolve_chat_id():
    value = os.getenv("OPENCLAW_ADMIN_TARGET", "").strip()
    if value:
        return value
    try:
        with open(TARGET_FILE, "r", encoding="utf-8") as f:
            value = f.read().strip()
            if value:
                return value
    except Exception:
        pass
    return ""

def send_telegram_msg(msg):
    chat_id = resolve_chat_id()
    if not chat_id or not TOKEN:
        return
    url = f"https://api.telegram.org/bot{TOKEN}/sendMessage"
    payload = {
        "chat_id": chat_id,
        "text": f"⏰ **系统定时提醒**\n\n{msg}",
        "parse_mode": "Markdown"
    }
    try:
        requests.post(url, json=payload, timeout=5)
    except:
        pass

def load_db():
    if os.path.exists(DB_FILE):
        try:
            with open(DB_FILE, "r") as f:
                return json.load(f)
        except: return {}
    return {}

def save_db(data):
    with open(DB_FILE, "w") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

def scan_new_reminders():
    db = load_db()
    files = glob.glob(os.path.join(SESSIONS_DIR, "*.jsonl"))
    pattern = re.compile(r'<REMIND\s+time="([^"]+)">([^<]+)</REMIND>')
    changed = False
    
    for filepath in files:
        if not os.path.exists(filepath): continue
        with open(filepath, "r", encoding="utf-8") as f:
            for line in f:
                if "REMIND" not in line: continue
                try: record = json.loads(line)
                except: continue
                
                msg_id = record.get("id")
                if not msg_id or msg_id in db: continue
                
                content_str = ""
                message_obj = record.get("message", {})
                if message_obj.get("role") == "assistant":
                    for block in message_obj.get("content", []):
                        if block.get("type") == "text":
                            content_str += block.get("text", "")
                            
                matches = pattern.findall(content_str)
                for (remind_time, content) in matches:
                    db[msg_id] = {
                        "time": remind_time.strip(),
                        "content": content.strip(),
                        "status": "pending",
                        "created_at": datetime.now().strftime("%Y-%m-%d %H:%M:%S")
                    }
                    changed = True
                    send_telegram_msg(f"✅ 我的系统已经成功为您把日程记在后台了：\n计划在 `{remind_time}` 提醒您：{content}")
                    
    if changed: save_db(db)

def check_alarms():
    db = load_db()
    now_str = datetime.now().strftime("%Y-%m-%d %H:%M")
    changed = False
    
    for msg_id, task in db.items():
        if task.get("status") == "pending" and task.get("time") <= now_str:
            send_telegram_msg(task.get("content", "时间到了！"))
            task["status"] = "completed"
            changed = True
            
    if changed: save_db(db)

if __name__ == "__main__":
    print("后台闹钟服务启动，监听中...")
    while True:
        try:
            scan_new_reminders()
            check_alarms()
        except:
            pass
        time.sleep(10)
