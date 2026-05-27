# dretion 系统规格说明

> 记录日期：2026-05-27
> 最后更新：2026-05-27

---

## 一、项目定位

软件版本追踪工具。录入需要监控的软件，自动检测官方发布的最新版本，与当前部署版本对比，标记差异。

单端 PC Web。全部页面需要登录才能访问。

---

## 二、数据模型

### 2.1 software_entries（软件条目）

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | INTEGER PK | 自增 | 主键 |
| name | TEXT | ✓ | 软件名称 |
| website | TEXT | | 官网或仓库地址 |
| check_type | TEXT | ✓ | `github_release` / `api` / `html_scrape` |
| check_config | TEXT (JSON) | ✓ | 检测配置，结构取决于 check_type |
| current_version | TEXT | | 当前部署版本号 |
| current_version_type | TEXT | | `manual` / `api` / `html_scrape` |
| current_version_config | TEXT (JSON) | | 当前版本获取配置，manual 时为 null |
| latest_version | TEXT | | 官方最新版本 |
| last_checked_at | TEXT (ISO8601) | | 最后检测时间 |
| latest_found_at | TEXT (ISO8601) | | 最新版本首次发现时间 |
| notify_channels | TEXT (JSON) | | `["ntfy","email"]` |
| enabled | INTEGER | | 是否启用，默认 1 |
| created_at | TEXT (ISO8601) | | |
| updated_at | TEXT (ISO8601) | | |

### 2.2 version_history（版本历史）

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER PK | 主键 |
| software_id | INTEGER | 关联软件 |
| version | TEXT | 版本号 |
| detected_at | TEXT (ISO8601) | 首次发现该版本的时间 |
| source | TEXT | 来源（check_type） |

去重规则：只在与上一条历史记录的版本不同时才写入。同一版本不重复记录。

### 2.3 settings（全局设置，固定 id=1）

| 字段 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| github_token | TEXT | null | GitHub Token |
| check_interval_minutes | INTEGER | 360 | 自动检测间隔（分钟） |
| check_cache_minutes | INTEGER | 10 | 检测缓存时间（分钟） |
| notify_config | TEXT (JSON) | `{}` | 通知渠道配置 |

**notify_config 结构：**
```json
{
  "ntfy":   {"server": "https://ntfy.sh", "topic": "xxx"},
  "gotify": {"server": "https://gotify.example.com", "token": "xxx"},
  "email":  {"smtp_host": "...", "smtp_port": 587, "username": "...", "password": "...", "from": "...", "to": "..."}
}
```

---

## 三、版本检测方式

### 3.1 GitHub Release

1. 调 `GET /repos/{owner}/{repo}/releases/latest`
2. 按 JSONPath 提取，默认 `.tag_name`
3. 自动使用 `github_token` 认证

配置：`{"repo": "nginx/nginx", "expression": ".tag_name"}`

### 3.2 HTTP API

1. 发 HTTP 请求到指定 URL
2. 按 JSONPath 提取
3. 支持 GET/POST/PUT/PATCH/DELETE/HEAD
4. 支持 Basic/Bearer/自定义 Header 认证

配置：`{"url": "...", "method": "GET", "expression": ".version", "auth": {...}}`

### 3.3 HTML 抓取

1. 发 HTTP 请求获取页面
2. 按 CSS 选择器提取版本

配置：`{"url": "...", "method": "GET", "selector": ".version > a"}`

---

## 四、当前部署版本获取

| 方式 | 说明 |
|------|------|
| manual | 手动填写 |
| api | 调内部 API 获取 |
| html_scrape | 抓取页面获取 |

检测时同步拉取当前版本并更新 `current_version`。拉取失败不影响最新版本检测。

---

## 五、版本状态

| 状态 | 颜色 | 条件 |
|------|------|------|
| 已最新 | 🟢 绿 | `currentVersion == latestVersion` |
| 有更新 | 🔴 红 | 两者都有值且不相等 |
| 待确认 | 🟡 黄 | `currentVersion` 为空 |

版本比较使用 `github.com/Masterminds/semver/v3`。

---

## 六、检测缓存

缓存基于 `last_checked_at`（每次实际检测后更新）：

1. 读取 `check_cache_minutes`
2. 如果 `last_checked_at` 距现在 ≤ 缓存时间 → 跳过检测，返回上次的版本号
3. 超时 → 执行完整检测，更新 `last_checked_at`

检测失败（网络错误等）不更新 `last_checked_at`，允许立即重试。

版本历史 `detected_at` 只在首次发现该版本时设置，不随检测更新。

---

## 七、API 接口

全部接口需要 `Authorization: Bearer <token>`，登录接口除外。

### 7.1 认证

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | `/api/login` | 密码登录 → `{"token": "..."}` |

### 7.2 业务接口

| 方法 | 路径 | 说明 |
|------|------|------|
| GET | `/api/software` | 软件列表，`?filter=outdated\|untracked` |
| GET | `/api/software/:id` | 软件详情 |
| GET | `/api/software/:id/history` | 版本历史 |
| POST | `/api/software` | 新增 |
| PUT | `/api/software/:id` | 编辑 |
| DELETE | `/api/software/:id` | 删除 |
| POST | `/api/check/:id` | 单条检测 → `CheckResult` |
| POST | `/api/check-all` | 全量检测 → `CheckResult[]` |
| GET | `/api/settings` | 获取设置 |
| PUT | `/api/settings` | 更新设置 |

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

**统一响应格式：**
```json
{"ok": true,  "data": { ... }}
{"ok": false, "error": {"code": "NOT_FOUND", "message": "..."}}
```

---

## 八、定时检测

- 启动后每 `check_interval_minutes` 执行一次全量检测
- 启动时立即执行一次
- 后台独立 goroutine

---

## 九、前端路由

未登录时任何路径显示登录页。登录后：

| 路径 | 页面 |
|------|------|
| `/` | 仪表盘 |
| `/settings` | 基本设置 |
| `/settings/notify` | 通知设置 |
| `/software/new` | 新增软件 |
| `/software/:id/edit` | 编辑软件 |
| `/software/:id/history` | 版本历史 |

---

## 十、布局与交互

### 10.1 全局布局

- 顶栏 56px：左 dretion 标识，右 仪表盘 | 基本设置 | 通知设置 | 退出
- 内容区 `max-width: 1200px` 水平居中，不做全宽拉伸
- 表单使用水平 label-input 布局（label 120px 右对齐，`items-start` + `pt-2` 对齐）

### 10.2 登录页

居中表单，max-width 380px。

### 10.3 仪表盘

表格列：名称 | 版本状态（当前 → 最新） | 状态标签 | 操作（检测 | 历史 | 编辑 | 删除）。

检测操作显示详细结果：版本号、缓存命中、错误原因。全部检测显示成功/失败统计。

### 10.4 新增/编辑软件表单

三段：基本信息 → 最新版本检测方式 → 当前部署版本。网站 URL 自动识别 GitHub 仓库并切换检测方式。

### 10.5 基本设置

- GitHub Token（密码模式）
- 自动检测间隔（下拉：1/3/6/12/24 小时）
- 检测缓存时间（下拉：1/5/10/30 分钟、1 小时）

### 10.6 通知设置

ntfy、Gotify、Email SMTP 三个渠道的配置表单。通知功能暂未连线。

---

## 十一、技术栈

**后端（Go）：**

| 用途 | 选型 |
|------|------|
| HTTP 框架 | chi |
| 数据库 | SQLite (modernc.org/sqlite) |
| JSONPath | oliveagle/jsonpath |
| CSS 选择器 | PuerkitoBio/goquery |
| 版本比较 | Masterminds/semver/v3 |
| 定时调度 | robfig/cron/v3 |

**前端（React）：**

| 用途 | 选型 |
|------|------|
| 框架 | React 18 + TypeScript |
| 构建 | Vite |
| 路由 | React Router v7 |
| 组件库 | shadcn/ui |
| 样式 | Tailwind CSS |

---

## 十二、部署

Go 编译单一二进制，React 构建产物置于 `server/public/`：

```bash
cd server && go build .
cd web && npm run build && cp -r dist ../server/public
./server/dretion-server
```

环境变量：

| 变量 | 必填 | 默认值 | 说明 |
|------|------|--------|------|
| `DRETION_PORT` | 否 | `8080` | |
| `DRETION_ADMIN_PASSWORD` | 二选一 | — | |
| `DRETION_ADMIN_TOKEN` | 二选一 | — | |
| `DRETION_DATA_DIR` | 否 | `.` | |
| `DRETION_DATABASE_URL` | 否 | `sqlite:dretion.db` | |

---

## 十三、项目结构

```
dretion/
├── server/
│   ├── main.go
│   ├── config/
│   ├── router/
│   ├── controller/
│   ├── service/
│   ├── dao/
│   ├── model/
│   ├── middleware/
│   ├── go.mod
│   └── go.sum
├── web/
│   ├── src/
│   │   ├── api/            # fetch 封装 + 类型定义
│   │   ├── components/     # ui 组件 (shadcn) + AuthGuard
│   │   ├── layouts/        # AppLayout（顶栏 + 居中）
│   │   ├── pages/          # 登录/仪表盘/表单/设置/版本历史
│   │   └── routes/         # React Router 配置
│   ├── package.json
│   └── vite.config.ts
└── docs/
    ├── SPEC.md
    └── decisions.md
```
