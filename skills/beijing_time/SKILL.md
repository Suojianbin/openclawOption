---
name: beijing_time
description: 获取当前标准的北京时间（Asia/Shanghai），用于设定定时任务或者回答用户时间问题时使用。
---

# 获取北京时间
当你需要知道当前准确的北京时间时，请使用 `exec` 工具运行以下脚本：

```bash
/Users/suojianbin/.openclaw/workspace/get_time.sh
```

这会返回标准格式的北京时间，例如：2026-03-05 15:30:00。在记录 `<REMIND>` 定时任务或使用 crontab 前，务必先调用该脚本对齐时间。
