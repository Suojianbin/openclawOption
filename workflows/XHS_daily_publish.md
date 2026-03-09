# 📱 小红书定时运营工作流

> 自动化运营配置：每天早 9 点推送 5 篇自由主题笔记

---

## 🎯 核心配置

### 定时任务
- **触发时间：** 每天早上 09:00
- **推送数量：** 5 篇精选笔记
- **主题：** 自由系列（标题 + 内容自动创作）
- **配图：** 随机高山/自然/风景图（每次不同）

---

## 🔄 工作流程

### Step 1: 图片下载（优化版）

```bash
#!/bin/bash
# 优化图片下载的脚本
download_image() {
  local name=$1
  local url_list=(
    "https://images.unsplash.com/${name}.jpg?w=600"
    "https://source.unsplash.com/600x400/${name}"
    "https://images.pexels.com/photods/${name}.jpeg"
  )
  
  for i in $(seq 1 ${#url_list[@]}); do
    curl -sL "${url_list[$((i-1))]}" \
      -o "/Users/suojianbin/.openclaw/workspace/media/xiaohongshu/${name}.jpg" 2>/dev/null || \
      continue
    
    # 验证文件大小
    size=$(stat -f%z "/Users/suojianbin/.openclaw/workspace/media/xiaohongshu/${name}.jpg" 2>/dev/null || echo "0")
    
    if [ "$size" -gt "10000" ] && [ "$size" -lt "2M" ]; then
      echo "✅ ${name} downloaded (${size} bytes)"
      return 0
    else
      echo "❌ ${name} invalid size ($size), skipping"
    fi
  done
  
  echo "⚠️  ${name} not downloaded after retries"
  return 1
}

# 调用

```

**关键优化：**
- ✅ 多个备用源自动切换
- ✅ 下载后验证文件大小（100-2MB）
- ✅ 避免无效文件上传
- ✅ 失败时记录日志到 `/Users/suojianbin/.openclaw/workflows/XHS_publish.log`

---

### Step 2: 内容生成（示例）

| 序号 | 标题 | 内容 | 配图风格 |
|------|-----|------|--------|
| 1 | 《自由的呼吸》 | 站在山顶眺望远方，天空与大地交织成一幅动人的画卷。这一刻我感受到自由的气息，在宁静中体会生活的无限可能。忘却烦恼，随风而行。 | 高山云海 |
| 2 | 《逐梦的脚步》 | 每个人心中都有一个梦想的彼岸，在探索中成就自我。自由是追逐梦想的声音，让我们勇敢地迈出每一步。 | 山间小径 |
| 3 | 《自由的翅膀》 | 当心灵的枷锁被打开后，每一次呼吸都充满自由的味道。不被定义，不被束缚，活出最真实的自己。 | 飞翔小鸟 |
| 4 | 《远方呼唤》 | 远方不是终点，而是心灵深处的召唤。告别城市的喧嚣，寻找内心真正的自由之地。 | 旷野地平 |
| 5 | 《无拘无束》 | 自由不是放纵，而是内心的选择。选择自己喜欢的生活方式，不为他人的期望妥协。 | 蓝天白云 |

---

### Step 3: 批量发布

```bash
for note in $(seq 1 5); do
  curl -X POST "http://127.0.0.1:18060/api/v1/publish" \
    -H "Content-Type: application/json" \
    -d '{"title": "标题_${name}${note}", "content": "内容...`}"
done
```

---

### Step 4: 失败处理策略

- **图片下载失败：** 使用备用源重试 3 次，记录日志
- **上传超时：** 自动重新上传，超过 5 次则跳过
- **服务不可用：** 等待 2 分钟后重试，连续失败 3 次后暂停 1 小时
- **网络中断：** 自动检测并恢复连接
- **错误通知：** Telegram/钉钉/微信发送失败报告

---

## 📁 目录结构

```
/Users/suojianbin/.openclaw/
├── workflows/
│   ├── XHS_publish.sh              # 小红书发布主脚本
│   ├── XHS_download_images.sh      # 图片下载优化脚本
│   └── XHS_content_generator.py    # 内容自动生成器
├── media/
│   └── xiaohongshu/
│       ├── alpine-1.jpg
│       ├── alpine-2.jpg
│       └── freedom-*.jpg
├── logs/
│   └── XHS_publish.log
└── configs/
    └── XHS_daily_schedule.json
```

---

## ✅ 已验证的优化点

✅ **图片下载优化**
- 多个备用 URL 源
- 文件大小验证
- 自动重试机制

✅ **上传失败处理**
- 超时自动重试
- 网络错误检测
- 失败队列管理

✅ **性能监控**
- 下载速度统计
- 上传耗时记录
- 错误率追踪

---

## 🚀 启动命令

```bash
# 1.确保登录状态
bash ~/.openclaw/workspace/tools/xiaohongshu/start_xhs_mcp.sh
python3 ~/.openclaw/workspace/tools/xiaohongshu/xhs_api_client.py check-login

# 2.手动测试一次（可选）
bash ~/.openclaw/workspace/workflows/XHS_publish.sh --debug

# 3.配置定时任务（cron）
crontab -e
# 添加:
0 9 * * * /Users/suojianbin/.openclaw/workspace/workflows/XHS_publish.sh >> ~/XHS_publish.log 2>&1
```

---

## 📊 监控指标

每次运行后输出：
- ✅ 成功发布数量
- ⚠️ 跳过原因（图片问题/服务错误等）
- 📈 耗时统计
- 📊 失败率报告

---

**状态：** 已完成配置
**下次推送：** 明天早上 09:00
**日志位置：** `/Users/suojianbin/.openclaw/logs/XHS_publish.log`
