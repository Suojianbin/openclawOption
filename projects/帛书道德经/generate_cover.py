#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
生成帛书道德经封面图
"""

from PIL import Image, ImageDraw, ImageFont
import os

# 创建封面图
img = Image.new('RGB', (1080, 1920), color='#3D5A80')
draw = ImageDraw.Draw(img)

# 尝试加载中文字体
try:
    font = ImageFont.truetype('/Library/Fonts/STHeiti.ttf', 72)
    font_small = ImageFont.truetype('/Library/Fonts/STHeiti.ttf', 48)
except Exception:
    try:
        font = ImageFont.truetype('/System/Library/Fonts/STHeiti.ttf', 72)
        font_small = ImageFont.truetype('/System/Library/Fonts/STHeiti.ttf', 48)
    except Exception:
        font = ImageFont.load_default()
        font_small = font

# 写文字
draw.text((540, 500), '帛书版', fill='white', anchor='mm', font=font)
draw.text((540, 620), '道德经', fill='white', anchor='mm', font=font)

# 保存
os.makedirs('/Users/suojianbin/.openclaw/workspace/projects/帛书道德经', exist_ok=True)
img.save('/Users/suojianbin/.openclaw/workspace/projects/帛书道德经/帛书道德经封面.jpg', 'JPEG', quality=95)
print('✓ 封面图已生成')
