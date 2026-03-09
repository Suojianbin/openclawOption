# fetch-url - 原始 HTTP 响应抓取工具

## 用途
获取非 HTML 内容的原始 HTTP 响应。

## 适用场景
- JSON API 响应
- XML 数据
- RSS/Atom 订阅
- CSV 文件
- 纯文本
- 文件下载

## 使用方式
```bash
fetch-url "https://api.example.com/data"
```

## 注意事项
- **不要**用于人类可读的 HTML 网页（使用 `fetch-webpage` 代替）
- 保留原始响应格式
- 适合机器间的数据传输

## 配置代理（可选）
可配合代理轮换实现白嫖：
```yaml
# mihomo 负载均衡
proxy-groups:
  - name: "lbrr"
    type: load-balance
    strategy: round-robin
```

## 技能位置
`~/.openclaw/workspace/skills/fetch-url/`