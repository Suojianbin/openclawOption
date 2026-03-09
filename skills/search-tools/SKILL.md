# 🔍 网页搜索与抓取技能

## 📚 可用工具列表

### 1️⃣ web_search (内置)
- **用途**: 使用 Brave Search API 进行网络搜索
- **特点**: 支持区域性和本地化搜索，返回标题、URL 和摘要
- **适用场景**: 快速获取最新信息、事实核查、超出模型知识截止时间的查询

### 2️⃣ web_fetch (内置)
- **用途**: 抓取网页并提取可读内容（HTML → 文本/Markdown）
- **特点**: 轻量级页面访问，无需浏览器自动化
- **适用场景**: 读取网页内容、获取文章、提取结构化数据

### 3️⃣ exa-search (免 Key 白嫖)
- **用途**: 使用 Exa AI Search API 进行网络搜索
- **特点**: 5 QPS 免 Key 额度（可选 API Key：https://dashboard.exa.ai/api-keys）
- **适用场景**: 多语言实时搜索、可验证引用的事实查询

### 4️⃣ google-search (免 Key 白嫖)
- **用途**: 使用 Google 搜索结果
- **特点**: 实时 Google 搜索数据，跨语言支持
- **适用场景**: 最新信息检索、事实核查、可验证引用

### 5️⃣ fetch-url (免 Key 白嫖)
- **用途**: 获取非 HTML 内容的原始 HTTP 响应
- **适用场景**: JSON、XML、RSS/Atom、CSV、纯文本、文件下载
- **注意**: 如果是需要转为 Markdown 的 HTML 网页，请使用 `fetch-webpage`

### 6️⃣ fetch-webpage (免 Key 白嫖)
- **用途**: 抓取网页并转换为 Markdown 格式
- **特点**: 提供具体 URL 即可转换
- **适用场景**: 人类可读的网页内容、文章提取、文档转换

## 🚀 使用建议

- **优先使用 exa-search/google-search**: 如果需要更广泛的搜索结果和可验证引用
- **使用 fetch-url**: 当需要原始数据（API 响应、文件下载）
- **使用 fetch-webpage**: 当需要人类可读的 Markdown 格式

## ⚙️ 配置说明

### 禁用内置工具（可选）
在 `~/.openclaw/openclaw.json` 中禁用内置工具：
```json
{
  "tools": {
    "web": {
      "search": {
        "enabled": false
      },
      "fetch": {
        "enabled": false
      }
    }
  }
}
```

### 安装新技能
将所有新加的 skills 文件放在 `~/.openclaw/workspace/skills/` 目录中。

### 代理负载均衡（可选）
配合 mihomo/Surge 实现白嫖破限制：
```yaml
# mihomo 示例
proxy-groups:
  - name: "lbrr"
    type: load-balance
    strategy: round-robin
    
rules:
  - DOMAIN,pure.md,lbrr
```

## 📖 技能文件位置
所有技能脚本位于：`~/.openclaw/workspace/skills/`