from PIL import Image, ImageDraw

# 创建图片
canvas_width = 1080
canvas_height = 1440
canvas = Image.new('RGB', (canvas_width, canvas_height), color='#F5EEE0')
draw = ImageDraw.Draw(canvas)

# 画边框
draw.rectangle([20, 20, canvas_width-20, canvas_height-20], fill='#F5EEE0', outline='#8B7355', width=6)

# 写标题
title_font = 64
x = canvas_width // 2
draw.text((x - title_font*15, 60), '帛书道德经', fill='#000000', font_size=title_font)

# 写第几章
draw.text((x - title_font*3, 160), '第 6 章', fill='#000000', font_size=title_font//2)

# 写内容
subtitle = '道冲而用之，\n而用之不盈。\n夫唯不盈，\n故能成民久。'
for line in subtitle.split('\n'):
    draw.text((x - title_font*2, 200), line, fill='#333333', font_size=title_font//3)

# 写今日心语
draw.text((x - title_font*15, 300), '✨ 今日心语：\n谦虚不是示弱。', fill='#555555', font_size=title_font//4)

# 保存
canvas.save('/Users/suojianbin/.openclaw/workspace/memory/帛书道德经封面_06.jpg')
print('封面图已生成！')
