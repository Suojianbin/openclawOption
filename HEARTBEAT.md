# HEARTBEAT.md - AI 资讯订阅服务

## ✅ 功能已启用
用户已订阅 **每日 AI 资讯推送**（每天 2 次）
- **推送时间**: 早上 10:00 / 下午 18:00
- **推送渠道**: Telegram（配置中遇到问题）
- **数据来源**: Hacker News + Reddit r/MachineLearning + r/artificial

## 📝 推送记录
- **首次测试**: 2026-03-03 14:45 ✅ 成功
- **2026-03-06 上午**: 多次尝试推送失败（chat ID/auth 问题）
- **2026-03-06 晚间**: 推送失败
- **2026-03-07 上午**: 待 10:00 推送

## 🤖 自动化逻辑
每当 heartbeat 触发时：
1. ⏰ 检查当前时间是否接近推送时段（±1 小时窗口）
2. 📡 调用 `web_fetch` 工具拉取：
   - Hacker News 首页
   - r/MachineLearning 热门
   - r/artificial 热门
3. 🗂️ 筛选 AI 相关内容（关键词过滤）
4. 📤 用 `message` 工具推送格式化摘要
5. 💾 更新 `memory/ai-news-state.json` 记录

## 📊 状态文件
路径：`memory/ai-news-state.json`

## 🛠️ 用户控制
- **停止订阅**: 用户说 "停止 AI 资讯" 或删除此文件内容
- **调整时间**: 修改 pushTimes 中的时间
- **临时推送**: 用户发送 "今日 AI 资讯" 可立即触发
- **Telegram 配置**: 如遇错误，请告知以便解决