# dretion

Latest version of software — 软件版本追踪工具。

录入需要监控的软件，自动检测官方发布的最新版本，与当前部署版本对比，标记差异。

## 功能

- 多方式版本检测：GitHub Release / HTTP API / HTML 抓取
- 灵活提取：JSONPath / CSS 选择器 / 正则 / 管道 / 原始输出
- 版本状态跟踪：已最新 / 有更新 / 待确认
- Agent 脚本：零依赖客户端，服务端提取，定时上报
- 通知预留：ntfy / Gotify / Email SMTP
- 自动定时检测 + 检测缓存
- Web 前端管理界面

## 快速开始

```bash
# 启动服务端
export DRETION_ADMIN_TOKEN=your-token
cd server && go run .

# 前端开发（另一个终端）
cd web && npm install && npm run dev
```

访问 http://localhost:8080。

## 部署

```bash
DRETION_PORT=8080 DRETION_ADMIN_TOKEN=xxx DRETION_DATA_DIR=/data ./server
```

### Docker

```bash
docker build -t dretion .
docker run -e DRETION_ADMIN_TOKEN=xxx -p 8080:8080 dretion
```

详细配置见环境变量表或 AGENTS.md。

## 技术栈

后端：Go + chi + SQLite (modernc) + robfig/cron  
前端：React 18 + TypeScript + Vite + shadcn/ui + Tailwind CSS

## License

MIT
