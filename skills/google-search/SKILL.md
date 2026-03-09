# google-search - Google 白嫖搜索技能

## 安装
文件放置在：`~/.openclaw/workspace/skills/google-search/`

## 使用
```bash
# 直接在 OpenClaw 中调用
google-search "AI news today"
```

## 特点
- 免 Key 白嫖
- 可配合代理负载均衡破限制
- 实时 Google 搜索结果
- 跨语言支持
- 可验证引用

## 配置代理（可选）
```yaml
# mihomo 负载均衡配置
proxy-groups:
  - name: "lbrr"
    type: load-balance
    strategy: round-robin

rules:
  - DOMAIN,pure.md,lbrr
```

## 工作原理
通过代理轮换实现白嫖，绕过 Google 每分钟请求数限制。