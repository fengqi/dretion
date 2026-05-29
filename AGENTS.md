# dretion

Go 后端 + React 前端，SQLite。功能规格见 `docs/SPEC.md`。

## 构建

```bash
cd server && go build . && go vet ./...
cd web && npm run build
```

## 目录结构

```
server/
├── main.go                    入口，初始化 DB → 调度器 → 路由
├── config/                    环境变量读取（仅 DRETION_ADMIN_TOKEN 必需）
├── router/                    路由注册 + 中间件挂载
├── controller/                参数校验、调用 service、写响应
├── service/                   业务逻辑（检测、提取、版本比较、调度）
│   ├── fetcher.go             HTTP 请求 + 浏览器头透传
│   ├── extract_version.go     通用提取（regex/pipe/none）
│   ├── extractor.go           JSONPath + CSS 选择器
│   ├── check_flow.go          检测编排
│   ├── checker.go             GitHub API / HTTP API / HTML 抓取
│   └── scheduler.go           cron 调度
├── dao/                       SQLite 操作
├── model/                     数据结构（Software, Settings, VersionHistory）
└── middleware/                 CORS、Bearer 认证

web/src/
├── api/client.ts              fetch 封装，JSON 对象↔字符串自动转换
├── components/                shadcn/ui 组件（不要手写）+ AuthGuard
├── layouts/AppLayout.tsx      顶栏 + max-w-[1200px] 居中 + Outlet
├── pages/                     页面组件
├── routes/                    React Router 配置
└── lib/                       cn() 工具函数
```

## 核心约定

- controller 只做参数校验+调用 service+写响应，不放业务逻辑
- service 不依赖 `http.Request`/`ResponseWriter`，纯 Go
- 全局配置（settings、token）在 service 内部直接从 `dao.GetSettings()` 取，不要从 controller 传进来
- 前端 `check_config`、`current_version_config`、`notify_config` 在 `client.ts` 收发时自动做 JSON 对象↔字符串转换
- 认证仅 `DRETION_ADMIN_TOKEN` 一个环境变量，启动时未设置拒绝启动
- Login 接口不校验密码，直接返回静态 token
- `FetchHTTP` 透传浏览器 `User-Agent`、`Accept`、`Accept-Language`（从 context 读取）
- 提取方式分三种（regex/pipe/none），通用 `service.ExtractVersion()` 实现
- Agent 脚本零外部依赖，JSON 解析用 grep/cut；提取在服务端完成
- 安装命令为一键式 `curl URL | sh`，token 由服务端动态注入

## 容易踩的

- **不要加 `<React.StrictMode>`**，effect 会执行两次
- **useEffect/useCallback 依赖数组别放 `toast`**，`useToast()` 每次返回新引用
- **FormRow 用 `items-start` + label `pt-2`**，不用 `items-center`
- **AuthForm 不设外边框**，由外层 FormRow 控制布局
- **历史去重用上一条 version_history 比较**，不是 `current_version`
- **缓存用 `last_checked_at`**，不是 `version_history.detected_at`
- SQLite 用 `modernc.org/sqlite`，纯 Go 无 cgo
- **不要硬编码浏览器头**，从请求上下文透传实时值
- **不要设置 `Accept-Encoding: br`**，Go 标准库不处理 brotli，会导致乱码
