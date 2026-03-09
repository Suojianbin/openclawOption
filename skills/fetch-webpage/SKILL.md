# fetch-webpage - 网页转 Markdown 工具

## 用途
将网页转换为 Markdown 格式。

## 适用场景
- 人类可读的网页内容
- 文章提取
- 文档转换
- 博客阅读

## 使用方式
```bash
fetch-webpage "https://example.com/article"
```

## 与 fetch-url 的区别
- `fetch-webpage`: **HTML**网页转 Markdown
- `fetch-url`: **非 HTML**内容（JSON、XML、文件等）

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
`~/.openclaw/workspace/skills/fetch-webpage/`