#!/usr/bin/env python3
import json
from pathlib import Path

DATA_DIR = Path.home() / '.openclaw/workspace/tools/xiaohongshu/data'
COOKIES = DATA_DIR / 'cookies.json'

if not DATA_DIR.exists():
    DATA_DIR.mkdir(parents=True, exist_ok=True)

if not COOKIES.exists():
    COOKIES.write_text(json.dumps({}, ensure_ascii=False))
    print('created empty cookies.json at', COOKIES)
else:
    print('cookies.json already exists at', COOKIES)
