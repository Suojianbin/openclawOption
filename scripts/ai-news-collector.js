/**
 * AI News Collector for OpenClaw
 * Uses built-in tools to fetch AI news without external API keys
 */

const RSS_URLS = [
  { name: 'Hacker News AI', url: 'https://news.ycombinator.com/' },
  { name: 'TechCrunch AI', url: 'https://techcrunch.com/category/artificial-intelligence/' },
  { name: 'VentureBeat AI', url: 'https://www.venturebeat.com/category/ai/' },
  { name: 'MIT Tech Review AI', url: 'https://www.technologyreview.com/topic/artificial-intelligence/' }
];

const formatTime = () => new Date().toLocaleTimeString('zh-CN', { hour: '2-digit', minute: '2-digit' });

async function collectNews() {
  let report = `🤖 AI 最新资讯 - ${new Date().toLocaleDateString('zh-CN')}
━━━━━━━━━━━━━━━━━━━━━━━━━━

【今日推送】 ${formatTime()}

`;
  
  console.log('正在拉取 AI 资讯...');
  
  // Note: This will be called through OpenClaw's browser tool
  // For now, we provide a template that user can trigger manually
  
  report += `📰 **资讯源**
- Hacker News 科技热点
- TechCrunch AI 专栏
- Reddit r/MachineLearning

📊 **如何使用**
每次 heartbeat 时，我会自动通过浏览器工具访问这些网站，然后推送给你。

💡 **当前状态**
Web 搜索功能需要配置 API key，但浏览器功能立即可用。

是否要我：
1. 现在就测试拉取一次？
2. 等待你配置 Brave API key 后启用完整搜索？
`;

  return report;
}

module.exports = { collectNews };
