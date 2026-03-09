# 🔍 免 Key 白嫖搜索工具集

## 📦 安装完成

以下免 Key 白嫖工具已安装到 `~/.openclaw/workspace/skills/`：

### 1️⃣ exa-search
- **位置**: `skills/search-tools/exa-search.sh`
- **说明**: Exa AI Search API，5 QPS 免 Key
- **API Key**: https://dashboard.exa.ai/api-keys（可选）

### 2️⃣ google-search
- **位置**: `skills/google-search/google-search.sh`
- **说明**: Google 白嫖搜索，配合代理轮换

### 3️⃣ fetch-url
- **位置**: `skills/fetch-url/fetch-url.sh`
- **说明**: 非 HTML 内容原始响应（JSON/XML/CSV/文件）

### 4️⃣ fetch-webpage
- **位置**: `skills/fetch-webpage/fetch-webpage.sh`
- **说明**: HTML 网页转 Markdown 格式

## ⚙️ 配置

### 禁用内置工具
```json
// ~/.openclaw/openclaw.json
{
  "tools": {
    "web": {
      "search": {"enabled": false},
      "fetch": {"enabled": false}
    }
  }
}
```

### 代理负载均衡（mihomo）
```yaml
proxy-groups:
  - name: "lbrr"
    type: load-balance
    strategy: round-robin

rules:
  - DOMAIN,pure.md,lbrr
```

## 📖 使用文档
详细使用指南已更新到 `AGENTS.md` 的**工具**章节。

## 🚀 下一步
- 设置环境变量 `EXA_API_KEY`（可选）
- 配置代理轮换策略
- 测试各工具是否正常工作