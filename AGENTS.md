# dretion

> ⚠️ 本文档描述与代码可能不同步。修改代码逻辑（新增字段、改 API 参数、改模型默认值等）后，必须同步更新本文档的对应章节，避免下一个 agent 拿到过时的描述。

Go 后端 + React 前端，SQLite。

## 构建

```bash
cd server && go build . && go vet ./...
cd web && npm run build
```

## Docker

```bash
# 持久化 SQLite 数据
docker run -d -p 8080:8080 -v /host/path/data:/data -e DRETION_ADMIN_TOKEN=xxx dretion
```

镜像内 `DRETION_DATA_DIR=/data`，声明了 `VOLUME /data`，挂载后数据库文件保存在 `/data/dretion.db`。

## 环境变量

| 变量 | 必填 | 默认值 | 说明 |
|------|------|--------|------|
| `DRETION_PORT` | 否 | `8080` | 监听端口 |
| `DRETION_ADMIN_TOKEN` | 是 | — | API 认证 token，未设置时服务拒绝启动 |
| `DRETION_DATA_DIR` | 否 | `.`（Docker 镜像内为 `/data`） | 数据目录 |
| `DRETION_DATABASE_URL` | 否 | `sqlite:dretion.db` | 数据库连接 |

## 目录结构

```
server/
├── main.go                    入口，初始化 DB → 调度器 → 路由
├── config/                    环境变量读取
├── router/                    路由注册 + 中间件挂载
├── controller/                参数校验、调用 service、写响应
├── service/                   业务逻辑（检测、提取、调度、通知）
│   ├── fetcher.go             HTTP 请求 + 浏览器头透传
│   ├── extract_version.go     通用提取（regex/pipe/none）
│   ├── extractor.go           JSONPath + CSS 选择器
│   ├── check_flow.go          检测编排
│   ├── checker.go             GitHub API / HTTP API / HTML 抓取
│   ├── notify.go              通知推送（ntfy/Gotify/Bark/Server酱³）
│   └── scheduler.go           cron 调度
├── dao/                       SQLite 操作
├── model/                     数据结构（Software, Settings, VersionHistory）+ 版本比较（version.go）
└── middleware/                 CORS、Bearer 认证

web/src/
├── api/client.ts              fetch 封装，JSON 对象↔字符串自动转换
├── components/                shadcn/ui 组件（不要手写）+ AuthGuard
│   ├── ExtractModeSection.tsx 提取方式选择 + 提取测试 + AI 提示词一体组件
│   ├── AuthForm.tsx           认证配置表单（Basic/Bearer/Header）
│   └── switch.tsx             开关组件（启用/禁用）
├── layouts/AppLayout.tsx      顶栏 + max-w-[1200px] 居中 + Outlet
├── pages/                     页面组件
├── routes/                    React Router 配置
└── lib/                       cn() 工具函数
```

## 数据模型

### software_entries

| 字段 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| id | INTEGER PK | 自增 | 主键 |
| name | TEXT | | 软件名称 |
| website | TEXT | `''` | 官网或仓库地址 |
| check_type | TEXT | | `github_release` / `api` / `html_scrape` |
| check_config | TEXT (JSON) | `'{}'` | 检测配置，结构取决于 check_type |
| current_version | TEXT | `''` | 当前部署版本号 |
| current_version_type | TEXT | `'manual'` | `manual` / `api` / `html_scrape` / `agent` |
| current_version_config | TEXT (JSON) | `''` | 当前版本获取配置 |
| latest_version | TEXT | `''` | 官方最新版本 |
| last_checked_at | TEXT (ISO8601) | `''` | 最后检测时间 |
| latest_found_at | TEXT (ISO8601) | `''` | 最新版本首次发现时间 |
| enabled | INTEGER | `1` | 是否启用 |
| created_at | TEXT (ISO8601) | `datetime('now')` | |
| updated_at | TEXT (ISO8601) | `datetime('now')` | |

### version_history

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER PK | 主键 |
| software_id | INTEGER | 关联 software_entries.id |
| version | TEXT | 版本号 |
| detected_at | TEXT (ISO8601) | 首次发现该版本的时间 |
| source | TEXT | 来源（check_type） |

去重规则：只在与上一条历史记录的版本不同时才写入。同一版本不重复记录。

### settings（key-value 表）

两列：`key TEXT PRIMARY KEY`，`value TEXT NOT NULL`。DAO 用 switch 映射到 Go struct。

| key | value 说明 | 默认值 |
|-----|-----------|--------|
| `github_token` | GitHub Token | `''` |
| `check_interval_minutes` | 自动检测间隔（分钟） | `360` |
| `check_cache_minutes` | 检测缓存时间（分钟） | `10` |
| `http_timeout_seconds` | 网络请求超时（秒），作用于所有经 `FetchHTTP` 发出的请求 | `30` |
| `http_retry_count` | 网络请求重试次数，仅网络错误（连接失败、超时）时重试，收到 HTTP 响应不重试 | `0` |
| `notify_config` | 通知渠道配置（JSON 字符串） | `{}` |
| `notify_channel` | 通知渠道（ntfy/gotify/bark/serverchan3） | `''` |
| `agent_endpoint` | Agent 上报地址（dretion 公网可达 URL） | `''` |
| `agent_report_frequency` | Agent 上报频率 | `weekly` |
| `page_size` | 列表每页条数 | `10` |

**notify_config 结构：**
```json
{
  "ntfy":       {"server": "https://ntfy.sh", "topic": "xxx"},
  "gotify":     {"server": "https://gotify.example.com", "token": "xxx"},
  "bark":       {"server": "https://api.day.app", "device_keys": ["key1","key2"]},
  "serverchan3": {"uid": "xxx", "sendkey": "SCUxxxxx..."}
}
```

## API 接口

### 认证

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | `/api/login` | 返回静态 token（无需密码验证） |

无需认证（使用 `?token=` query param 验证）：
| GET | `/api/software/{id}/install.sh` | 安装脚本 |

其余接口需要 `Authorization: Bearer <token>`。

### 业务接口

| 方法 | 路径 | 说明 |
|------|------|------|
| GET | `/api/software` | 软件列表，`?q=` 搜索，`?status=outdated\|untracked\|uptodate` 筛选，`?page=` `?page_size=` 分页 |
| GET | `/api/software/:id` | 软件详情 |
| GET | `/api/software/:id/history` | 版本历史 |
| POST | `/api/software` | 新增 |
| PUT | `/api/software/:id` | 编辑 |
| PUT | `/api/software/:id/enabled` | 切换启用状态，body `{"enabled": true/false}` |
| DELETE | `/api/software/:id` | 删除 |
| POST | `/api/software/:id/report` | agent 版本上报，body `{"version"\|"raw_output": "..."}` |
| GET | `/api/software/:id/agent.sh` | agent 安装脚本（动态生成，Header X-Checksum-Sha1） |
| GET | `/api/software/:id/agent-script` | agent 命令配置 `{"command":"...","output_source":"..."}` |
| POST | `/api/software/:id/agent-script/test` | agent 提取测试 |
| POST | `/api/check/:id` | 单条检测 → `CheckResult` |
| POST | `/api/check-all` | 全量检测 → `CheckResult[]` |
| POST | `/api/check-preview` | 检测预览：传入 check_config + extract_mode，返回真实响应和提取结果 |
| POST | `/api/extract-test` | 通用提取测试：传入 raw_output + extract_mode → 提取结果 |
| GET | `/api/settings` | 获取设置 |
| PUT | `/api/settings` | 更新设置 |

**统一响应格式：**

```json
{"ok": true,  "data": { ... }}
{"ok": false, "error": {"code": "NOT_FOUND", "message": "..."}}
```

**CheckResult：**
```json
{
  "software_id": 1,
  "name": "nginx",
  "cached": false,
  "latest_version": "1.27.4",
  "current_version": "1.26.0",
  "error": ""
}
```

## 版本检测

### 检测方式

**GitHub Release：** `GET /repos/{owner}/{repo}/releases/latest`，按 JSONPath 提取（默认 `.tag_name`），自动使用 `github_token`。配置：`{"repo": "nginx/nginx", "expression": ".tag_name"}`

**HTTP API：** 发 HTTP 请求，按 JSONPath 提取。支持 GET/POST/PUT/PATCH/DELETE/HEAD，支持 Basic/Bearer/自定义 Header。配置：`{"url": "...", "method": "GET", "expression": ".version", "auth": {...}}`

可选 `header` 字段直接从**响应头**取值（如 `{"url": "...", "header": "X-Version-Id"}`），设置后跳过 body 的 JSONPath 提取；响应头不存在该字段时报错。响应头的值仍会经过 regex/pipe 提取链处理（如 Mattermost `X-Version-Id` 为 `12.0.1.构建号.commitHash.true`，配 `extract_regex: ^\d+\.\d+\.\d+` 裁成 `12.0.1`）。前端表单填写"响应头字段"后隐藏"表达式"输入。

**HTML 抓取：** 发 HTTP 请求获取页面，CSS 选择器提取。配置：`{"url": "...", "method": "GET", "selector": ".version > a", "auth": {...}}`

### 提取方式

三种检测方式都可选配提取方式，串联使用：

1. 先 JSONPath / CSS 选择器筛选出元素文本
2. 再对筛选结果做 regex/pipe/none 提取

提取逻辑统一在 `fetchLatestVersion` / `fetchCurrentVersion` 末尾执行，checker 函数只负责获取数据和结构化提取（JSONPath/CSS）。

### 当前部署版本获取

| 方式 | 说明 |
|------|------|
| manual | 手动填写 |
| api | 调内部 API 获取，支持提取方式（regex/pipe/none） |
| html_scrape | 抓取页面获取，支持提取方式（regex/pipe/none） |
| agent | 自动上报（agent 脚本） |

`api` 和 `html_scrape` 类型的提取方式与最新版本检测一致：先 JSONPath/CSS 选择器筛选，再对结果做提取。`api` 类型同样支持 `header` 响应头取值（见上文 HTTP API 检测方式）。

### Agent 自动上报

client 机器通过 agent 脚本自动上报当前版本，适用于不方便从 HTTP 获取的部署环境。

**流程：**

1. 软件编辑页配置 agent 参数：检测命令、输出来源、提取方式
2. 复制安装命令到 client 机器执行
3. Install 脚本自动检测 OS（alpine/ubuntu/debian/centos/arch），创建 `~/.local/bin/dretion.sh`，设置定时任务（alpine: `/etc/periodic/daily/`；ubuntu/debian: systemd timer；其他: crontab）
4. Agent 脚本每日执行：自更新（sha1 校验）→ 拉取命令配置 → 执行原始命令 → POST `{"raw_output":"..."}` → 服务端提取版本号

提取在服务端完成，agent 零外部依赖（JSON 解析用 grep/cut）。

### 版本状态

| 状态 | 颜色 | 条件 |
|------|------|------|
| 已最新 | 🟢 绿 | `currentVersion >= latestVersion`（当前版本不低于最新版本，官方版本抓取滞后也算已最新）；非 semver 格式（如 MinIO 的 `RELEASE.日期T时间Z`）时字符串相等（CleanVersion 归一化后） |
| 有更新 | 🔴 红 | `currentVersion < latestVersion`；或版本号无法解析为 semver 且字符串不相等（版本变了，报有更新而非待确认，避免漏发通知） |
| 待确认 | 🟡 黄 | `currentVersion` 或 `latestVersion` 为空 |

版本比较使用 `github.com/Masterminds/semver/v3`，实现见 `model/version.go` 的 `CompareVersions`。

- 该状态由后端派生，`GET /api/software` 和 `GET /api/software/:id` 返回的每条记录带 `status` 字段（`unknown` / `current` / `outdated`），前端徽章直接读该字段，不再自行比对字符串。
- 列表筛选 `?status=` 的三个取值（`untracked` / `uptodate` / `outdated`）分别对应上述三种状态。因 SQLite 无法做 semver 比较，`dao.ListSoftware` 在 Go 层完成状态过滤和分页。

### 检测缓存

缓存仅作用于**远程最新版本获取**；当前部署版本（api/html_scrape）每次检测都重新获取并落库，不受缓存影响。缓存检查在远程 HTTP 请求之前执行：

1. 读取 `check_cache_minutes`
2. `latest_version` 非空且 `last_checked_at` 距现在 ≤ 缓存时间 → 跳过远程检测，使用已缓存的最新版本；当前部署版本仍重新获取
3. `latest_version` 为空或超时 → 执行完整检测并更新 `last_checked_at`

远程检测失败（网络错误等）不更新 `last_checked_at`，允许立即重试；缓存命中时也不更新 `last_checked_at`（远程未重新检测）。
版本历史 `detected_at` 只在该版本与 `software_entries.latest_version` 不同时才写入。

### 浏览器头透传

前台点击「检测」时，前端 `fetch` 请求自动携带浏览器原生 User-Agent。后端 controller 读取 `r.Header` 中的 `User-Agent`、`Accept`、`Accept-Language` 存入 context，`FetchHTTP` 透传到外部请求。定时器触发的自动检测不受影响，使用默认值。

### 定时检测

- 启动后每 `check_interval_minutes` 执行一次全量检测
- 启动时立即执行一次
- 后台独立 goroutine
- agent 类型不参与定时检测，由外部 agent 定时上报

## 前端路由

| 路径 | 页面 |
|------|------|
| `/` | 仪表盘 |
| `/settings` | 基本设置 |
| `/settings/notify` | 通知设置 |
| `/software/new` | 新增软件 |
| `/software/:id/edit` | 编辑软件 |
| `/software/:id/history` | 版本历史 |

## 核心约定

- controller 只做参数校验+调用 service+写响应，不放业务逻辑
- service 不依赖 `http.Request`/`ResponseWriter`，纯 Go
- 全局配置（settings、token）在 service 内部直接从 `dao.GetSettings()` 取，不要从 controller 传进来
- 前端 `check_config`、`current_version_config`、`notify_config` 在 `client.ts` 收发时自动做 JSON 对象↔字符串转换
- Login 接口不校验密码，直接返回静态 token
- `FetchHTTP` 透传浏览器 `User-Agent`、`Accept`、`Accept-Language`（从 context 读取）
- 提取方式分三种（regex/pipe/none），通用 `service.ExtractVersion()` 实现
- 提取逻辑统一在 `fetchLatestVersion` / `fetchCurrentVersion` 末尾执行，三个 `Check*` 函数只负责 HTTP 请求 + JSONPath/CSS 选择器
- 所有出站网络请求（版本检测、当前部署版本 api/html_scrape、通知推送）统一走 `service.FetchHTTP`，超时/重试从 settings 读取；4xx/5xx 统一报错（格式 `HTTP <code>: <body>`，GitHub release 404 回退 tags 依赖该格式）
- check_config 和 current_version_config 的 `extract_mode` / `extract_regex` / `extract_pipe` 字段由 `extractConfig` struct 统一解析
- Agent 脚本零外部依赖，JSON 解析用 grep/cut；提取在服务端完成
- 安装命令为一键式 `curl URL | sh`，token 由服务端动态注入
- 新建软件默认 `enabled = true`；编辑时若请求未传 `enabled` 则保留旧值，不会被 Go bool 零值覆盖

## 容易踩的

- **不要加 `<React.StrictMode>`**，effect 会执行两次
- **useEffect/useCallback 依赖数组别放 `toast`**，`useToast()` 每次返回新引用
- **FormRow 用 `items-start` + label `pt-2`**，不用 `items-center`
- **AuthForm 不设外边框**，由外层 FormRow 控制布局
- **历史去重与 `software_entries.latest_version` 比较**，不是 `version_history` 上一条
- **缓存用 `last_checked_at`**，不是 `version_history.detected_at`
- **model 不用指针**，`Software` 和 `Settings` 所有字段都是 `string`，空值用 `""` 而非 nil
- SQLite 用 `modernc.org/sqlite`，纯 Go 无 cgo
- **不要硬编码浏览器头**，从请求上下文透传实时值
- **不要设置 `Accept-Encoding: br`**，Go 标准库不处理 brotli，会导致乱码

## 技术栈

后端：

| 用途 | 选型 |
|------|------|
| HTTP 框架 | chi |
| 数据库 | SQLite (modernc.org/sqlite) |
| JSONPath | oliveagle/jsonpath |
| CSS 选择器 | PuerkitoBio/goquery |
| 版本比较 | Masterminds/semver/v3 |
| 定时调度 | robfig/cron/v3 |
| 类型转换 | spf13/cast |

前端：

| 用途 | 选型 |
|------|------|
| 框架 | React 18 + TypeScript |
| 构建 | Vite |
| 路由 | React Router v7 |
| 组件库 | shadcn/ui |
| 样式 | Tailwind CSS |

## 前端布局与交互

- 未登录时任何路径显示登录页（AuthGuard）
- 顶栏 56px：左 dretion 标识，右导航（仪表盘 / 基本设置 / 通知设置 / 退出）
- 内容区 `max-width: 1200px` 水平居中
- 登录页居中表单，max-width 380px
- 表单使用水平 label-input 布局（label 120px 右对齐，`items-start` + `pt-2`）
- 仪表盘表格列：名称 / 版本状态（有更新时显示 current → latest，版本一致只显示一个）/ 状态标签 / 启用开关 / 操作（检测 | 历史 | 编辑 | 删除）
- 新增/编辑软件三段：基本信息 → 最新版本检测方式 → 当前部署版本。网站 URL 自动识别 GitHub 并切换检测方式
- 最新版本检测和当前部署版本（api/html_scrape）共用 `ExtractModeSection` 组件，提取方式为 regex/pipe/none
- agent 模式额外显示检测命令、输出源、提取测试、AI 提示词、安装命令
- 通知设置（ntfy/Gotify/Bark/Server酱³）在检测到新版本时自动推送通知；判定条件为 `CompareVersions(current, latest) == outdated`，当前版本不低于最新版本时不推送
