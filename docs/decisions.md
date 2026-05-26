# 技术方案决策记录

> 记录日期：2026-05-26
> 用途：记录 dretion 项目所有已确定的技术方案和架构决策，便于后续开发和交接。

---

## 一、项目定位

软件版本追新工具。录入个人在用的软件，自动检测最新发布版本，与当前部署版本对比，差异时标记警示并推送通知。

**三端覆盖：**
- PC 网页（Flutter Web 构建）
- 管理后台（PC Web，独立路径 `/admin`）
- 手机 App（Android + iOS，只读查看）

---

## 二、技术栈

| 层 | 选择 | 理由 |
|------|------|------|
| 前端框架 | Flutter | 同一份 Dart 代码编译到 Web / Android / iOS，开发效率高 |
| 后端语言 | Dart | 前后端统一技术栈，减少维护成本 |
| HTTP 框架 | Shelf | Dart 官方出品，轻量、中间件模式、生态成熟 |
| 数据库 ORM | Drift | Dart 生态最成熟的 ORM，支持 SQLite / MySQL / PostgreSQL |
| HTML 解析 | `html` + `csslib` | Dart SDK 内置 html 解析器，csslib 提供 CSS Selector 能力 |
| JSON 提取 | 自定义 JSONPath 实现 | 轻量，按点分段路径提取，不引入第三方依赖 |
| 定时调度 | [`cron`](https://pub.dev/packages/cron) | 类 cron 表达式，精确到分钟 |
| 邮件通知 | [`mailer`](https://pub.dev/packages/mailer) | SMTP 协议封装完善，支持 SSL |
| 容器构建 | Docker 多阶段构建 | Dart 编译 + Flutter Web 构建 + distroless 运行镜像 |
| CI/CD | GitHub Actions | 打标签触发，构建产物发布到 GitHub Releases + GHCR |
| 文档站点 | Docusaurus | Markdown 驱动，可独立部署 |

**已移除的备选依赖：**
- `dotenv` — 改用直接读取 `Platform.environment`，更简单可靠
- `shelf_cors` — 不支持 null safety，改用自定义 CORS 中间件

**依赖选型原则：**
- 优先 dart 官方包（shelf、html、http）
- 其次选择维护活跃、下载量大的社区包
- 不引入体积过大或功能重叠的依赖

**代码生成依赖：**
- `drift_dev` + `build_runner` — 用于 Drift ORM 代码生成。修改 `tables.dart` 后需运行 `dart run build_runner build` 重新生成 `database.g.dart`。

---

## 三、架构设计

### 3.1 整体架构

```
┌─────────────────────────────────────┐
│         Flutter 前端                 │
│  ┌──────────┐  ┌──────────────────┐  │
│  │ Web 端   │  │  Mobile 端       │  │
│  │(PC浏览)  │  │(只读查看)         │  │
│  └──────────┘  └──────────────────┘  │
│  ┌────────────────────────────────┐  │
│  │  管理后台 (Web only)            │  │
│  │  /admin/ → 增删改软件 / 设置    │  │
│  └────────────────────────────────┘  │
└──────────────┬──────────────────────┘
               │ REST API (JSON)
┌──────────────▼──────────────────────┐
│     Dart 后端 (Shelf)               │
│                                     │
│  ┌──────────────────────────────┐   │
│  │  API Layer (router/handler)  │   │
│  ├──────────────────────────────┤   │
│  │  Checker   → Extract → Diff │   │
│  │  Notifier  → ntfy/Gotify/SMTP│   │
│  │  Scheduler → cron 定时触发   │   │
│  ├──────────────────────────────┤   │
│  │  Auth      → 单用户认证      │   │
│  │  Config    → env + settings  │   │
│  ├──────────────────────────────┤   │
│  │  Drift ORM → SQLite/PG/MySQL │   │
│  └──────────────────────────────┘   │
└─────────────────────────────────────┘
```

### 3.2 后端分层

| 层 | 目录 | 职责 |
|------|------|------|
| API 路由 | `api/` | 路由注册，请求/响应编解码 |
| 检测器 | `checker/` | 从外部源获取原始数据（GitHub API / HTTP API / HTML 抓取） |
| 提取器 | `extractor/` | 从原始数据中提取版本号（JSONPath / CSS Selector） |
| 通知器 | `notifier/` | 版本差异时推送通知（ntfy / Gotify / Email） |
| 调度器 | `scheduler/` | 内置定时器，定期触发全量检测 |
| 数据层 | `database/` | Drift ORM 表定义 + 连接管理 |
| 认证 | `auth/` | 单用户密码 / token 认证 |
| 配置 | `config/` | 环境变量 + 数据库存储的全局配置 |

### 3.3 Flutter 前端分层

| 层 | 目录 | 职责 |
|------|------|------|
| 数据模型 | `models/` | 与 API 响应对应的 Dart 数据类（`Software`, `VersionHistory`, `Settings`） |
| 服务层 | `services/` | HTTP 请求封装（`ApiService`），错误处理，认证 token 管理 |
| 公共页面 | `screens/public/` | 软件列表页、详情页（Web + Mobile 共用） |
| 管理页面 | `screens/admin/` | 登录、仪表盘、表单、设置（仅 Web 端） |
| 通用组件 | `widgets/` | `VersionBadge`、`SoftwareCard`、`FilterBar` 等跨页面复用 |

---

## 四、数据模型

### 4.1 数据库表

**software_entries 表**

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER PK | 主键自增 |
| name | TEXT NOT NULL | 软件名称 |
| website | TEXT | 官网地址 |
| check_type | TEXT NOT NULL | 检测方式：`github_release` / `api` / `html_scrape` |
| check_config | TEXT (JSON) | 检测配置（见下文说明） |
| current_version | TEXT | 当前部署版本号 |
| current_version_type | TEXT | 当前版本来源：`auto` / `manual` |
| current_version_config | TEXT (JSON) | 当前版本获取配置（`auto` 时与 check_config 共用） |
| notify_channels | TEXT (JSON) | 勾选的通知渠道：`["ntfy", "gotify", "email"]` |
| latest_version | TEXT | 最新检测到的发布版本 |
| last_checked_at | TEXT (ISO8601) | 最后检测时间 |
| latest_found_at | TEXT (ISO8601) | 最新版本发现时间 |
| enabled | INTEGER | 是否启用检测，默认 1 |
| created_at | TEXT (ISO8601) | 创建时间 |
| updated_at | TEXT (ISO8601) | 更新时间 |

**check_config JSON 结构示例：**

```json
// check_type = "github_release"
{"repo": "nginx/nginx"}

// check_type = "api"
{"url": "https://api.github.com/repos/nginx/nginx/releases/latest", "expression": ".tag_name"}

// check_type = "api" (POST)
{"url": "https://api.example.com/query", "method": "POST", "body": "{\"query\": \"latest\"}", "expression": ".data.version"}

// check_type = "html_scrape"
{"url": "https://nginx.org/en/download.html", "selector": "table#latest td:first-child a"}

// check_type = "html_scrape" (POST)
{"url": "https://example.com/page", "method": "POST", "body": "key=value", "selector": ".version"}
```

**version_history 表**

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER PK | 主键自增 |
| software_id | INTEGER | 关联 software_entries（应用层维护） |
| version | TEXT | 版本号 |
| detected_at | TEXT (ISO8601) | 检测到的时间 |
| source | TEXT | 来源信息 |

> 注：Dart 端的 Drift 代码生成后，`VersionHistory` 表对应的数据类名为 `VersionHistoryData`（避免与表类名冲突）。

**settings 表（全局设置，单行）**

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER PK | 固定为 1 |
| github_token | TEXT | GitHub Personal Access Token |
| check_interval_minutes | INTEGER | 检测间隔（分钟），默认 360 |
| notify_config | TEXT (JSON) | 通知渠道详细配置 |

**notify_config JSON 结构：**

```json
{
  "ntfy": {"server": "https://ntfy.sh", "topic": "dretion-updates"},
  "gotify": {"server": "https://gotify.example.com", "token": "xxx"},
  "email": {"smtp_host": "smtp.example.com", "smtp_port": 587, "smtp_use_ssl": false, "username": "xxx", "password": "xxx", "from": "xxx", "to": "xxx"}
}
```

`smtp_use_ssl` 为可选字段，默认 `false`。设为 `true` 时使用 SSL/TLS 加密连接（通常端口 465）。

---

## 五、核心流程设计

### 5.1 版本检测流程

```
1. 触发（定时 / 手动）
   ↓
2. checker 根据 check_type 获取原始数据
   ├── github_release → GitHub API（自动注入全局 GitHub Token）
   ├── api → HTTP GET 请求 URL
   └── html_scrape → HTTP GET 请求 URL + HTML 解析
   ↓
3. extractor 从原始数据提取版本号
   ├── JSONPath 表达式（如 .tag_name）
   └── CSS Selector（如 .version > a）
   ↓
4. 版本对比
   ├── 一致 → 更新 last_checked_at，不通知
   └── 不同 → 更新 latest_version，写入 version_history，触发通知
   ↓
5. 通知推送（如版本不同）
   └── 遍历该软件勾选的 notify_channels → 对应 notifier 发送
```

### 5.2 调度器优化

调度器不再通过 HTTP 回环调用检测接口，而是直接调用 `check_handler.dart` 中导出的 `checkSoftwareById()` 函数，避免：
- 额外的网络开销和端口依赖
- 内部 `/api/admin/check/:id` 路由的认证鉴权中间件

### 5.3 官网自动识别规则

软件官网填入 `github.com/<owner>/<repo>` 或 `https://github.com/<owner>/<repo>` 时：
- 检测方式自动预设为 GitHub Release
- 自动填充 `check_config.repo = "<owner>/<repo>"`
- 自动使用全局 GitHub Token（无需在软件级别单独配置）

### 5.4 版本差异标记规则

| 状态 | 颜色 | 条件 |
|------|------|------|
| 已是最新 | 🟢 绿 | 当前版本已设置，且latest_version == current_version |
| 有新版本 | 🔴 红 | 当前版本已设置，且latest_version > current_version（语义化版本对比） |
| 待确认 | 🟡 黄 | 当前版本未设置（manual 模式但未填写），或 latest_version 为空 |

---

## 六、API 接口设计

### 6.1 公开接口（无需认证）

| 方法 | 路径 | 说明 |
|------|------|------|
| GET | `/api/software` | 软件列表（支持 `?filter=all/outdated/untracked` 过滤） |
| GET | `/api/software/:id` | 软件详情 |
| GET | `/api/software/:id/history` | 版本变更历史 |

### 6.2 管理接口（需认证）

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | `/api/admin/login` | 登录，返回 token |
| GET | `/api/admin/software` | 管理端软件列表（含编辑操作信息） |
| POST | `/api/admin/software` | 新增软件 |
| PUT | `/api/admin/software/:id` | 编辑软件 |
| DELETE | `/api/admin/software/:id` | 删除软件 |
| POST | `/api/admin/software/:id/check` | 单条立即检测 |
| POST | `/api/admin/check-all` | 全部立即检测 |
| GET | `/api/admin/settings` | 获取全局设置 |
| PUT | `/api/admin/settings` | 更新全局设置 |

### 6.3 认证方式

- Header: `Authorization: Bearer <token>`
- token 来源：登录接口返回，或环境变量 `DRETION_ADMIN_TOKEN` 设置的静态 token

### 6.4 统一响应格式

```json
{
  "ok": true,
  "data": { ... },
  "error": null
}

// 错误时
{
  "ok": false,
  "data": null,
  "error": {"code": "NOT_FOUND", "message": "软件不存在"}
}
```

---

## 七、配置管理

### 7.1 环境变量（系统环境变量）

后端通过 `Platform.environment` 读取配置，不自动加载 `.env` 文件。
提供的 `.env.example` 模板可供用户自行 `source` 或设置到容器/系统环境中。

| 变量 | 必填 | 默认值 | 说明 |
|------|------|--------|------|
| `DRETION_DATABASE_URL` | 否 | `sqlite:dretion.db` | 数据库连接串（相对路径） |
| `DRETION_HOST` | 否 | `0.0.0.0` | 监听地址 |
| `DRETION_PORT` | 否 | `8080` | 监听端口 |
| `DRETION_ADMIN_PASSWORD` | 是（二选一） | — | 管理员密码 |
| `DRETION_ADMIN_TOKEN` | 是（二选一） | — | 管理员静态 token |
| `DRETION_DATA_DIR` | 否 | `.` | 数据目录（Flutter Web 静态文件位置） |

### 7.2 数据库配置（settings 表）

环境变量之外的可运行时修改的配置存储在 `settings` 表，通过管理后台设置页面修改。

---

## 八、UI / UX 设计

### 8.1 主题系统

- 初始内置 4 套主题：默认（蓝灰）、海洋、森林、暗黑
- 通过 Flutter `ThemeData` + `ThemeProvider` 实现
- 主题选择持久化到客户端本地（无需服务端存储）
- 结构上预留扩展口，新增主题只需加一个 ThemeData 定义

### 8.2 颜色系统

| 用途 | 默认主题 |
|------|---------|
| 主色 | Blue Grey 700 (#455A64) |
| 强调色 | Teal 500 (#009688) |
| 版本一致 | Green 600 (#43A047) |
| 版本差异 | Red 600 (#E53935) |
| 版本未设置 | Amber 600 (#FFB300) |
| 背景 | Grey 50 / White |
| 卡片背景 | White / Grey 100（暗黑模式下反色） |

### 8.3 页面布局

**公开列表页（核心页面）：**
- Web 端：顶部搜索栏 + 过滤标签（全部 / 有更新 / 未追踪），下方 2-3 列卡片网格
- 手机端：顶部搜索栏 + 过滤，下方单列卡片列表
- 每个卡片显示：软件名称、官网链接、状态图标、当前版本 → 最新版本、最后检查时间
- 卡片点击进入详情页

**软件详情页：**
- 基本信息（名称、官网、检测方式等）
- 版本变更时间线（version_history 按时间倒序）
- 最后一次检测结果详细信息

**管理后台仪表盘：**
- 表格列表：名称、当前版本、最新版本、状态、最后检查时间、操作按钮
- 顶栏：dretion 标识、导航（仪表盘 / 设置）、退出按钮
- 右上角 [+ 新增] 按钮
- 底部操作栏：[立即全部检测] 按钮

**设置页面：**
- GitHub Token 输入框（密码模式）
- 检测间隔选择
- 通知渠道配置列表（ntfy / Gotify / Email，每个可展开配置详情）
- [保存] 按钮

---

## 九、CI/CD 与部署

### 9.1 GitHub Actions 工作流

触发条件：推送 `v*` 标签

| Job | Runner | 产物 |
|------|--------|------|
| `server` | ubuntu-latest | `dretion-server-linux-x64`（Dart 编译二进制） |
| `flutter-web` | ubuntu-latest | `build/web/`（Flutter Web 静态文件） |
| `flutter-android` | ubuntu-latest | `*.apk` |
| `flutter-ios` | macos-latest | `build/ios/iphoneos/`（unsigned） |
| `docker` | ubuntu-latest | Docker 镜像推送至 GHCR |
| `release` | ubuntu-latest | 汇总所有产物，创建 GitHub Release |

### 9.2 Docker 部署

**Dockerfile 策略（多阶段构建）：**

```
Stage 1: dart:stable → compile server binary
Stage 2: flutter container → build web
Stage 3: gcr.io/distroless/base-debian12 → 合并 binary + web 静态文件
```

**运行方式：**

```bash
docker run -d \
  --name dretion \
  -p 8080:8080 \
  -v $PWD/data:/data \
  -e DRETION_DATABASE_URL=sqlite:///data/dretion.db \
  -e DRETION_ADMIN_PASSWORD=your-password \
  ghcr.io/<owner>/dretion-server:latest
```

容器内端口 8080 同时提供：
- REST API（`/api/...`）
- Flutter Web 前端（`/` 根路径）
- 管理后台（`/admin/...`）

### 9.3 裸机部署

```bash
# 下载对应平台的二进制
wget https://github.com/<owner>/dretion/releases/download/v0.1.0/dretion-server-linux-x64
chmod +x dretion-server-linux-x64

# 下载 Web 前端
wget https://github.com/<owner>/dretion/releases/download/v0.1.0/web-build.tar.gz
tar xzf web-build.tar.gz

# 运行
DRETION_ADMIN_PASSWORD=your-password ./dretion-server-linux-x64
```

---

## 十、项目目录结构

```
dretion/
├── .github/
│   └── workflows/
│       └── release.yml                  # CI/CD 发布工作流
├── backend/                             # Dart 后端
│   ├── bin/
│   │   └── server.dart                  # 服务入口（含 CORS、SPA fallback、调度器）
│   ├── lib/src/
│   │   ├── api/                         # API 路由与处理器
│   │   │   ├── router.dart
│   │   │   ├── auth_handler.dart
│   │   │   ├── software_handler.dart    # 公开接口
│   │   │   ├── admin_handler.dart       # 管理 CRUD
│   │   │   ├── settings_handler.dart
│   │   │   └── check_handler.dart       # 检测触发 + 版本对比 + 通知
│   │   ├── checker/                     # 版本检测器
│   │   │   ├── checker.dart             # 接口定义
│   │   │   ├── github_checker.dart
│   │   │   ├── api_checker.dart
│   │   │   └── html_checker.dart
│   │   ├── extractor/                   # 版本提取引擎
│   │   │   ├── extractor.dart           # 接口定义
│   │   │   ├── json_path_extractor.dart # 自定义 JSONPath 实现
│   │   │   └── css_selector_extractor.dart
│   │   ├── notifier/                    # 通知推送
│   │   │   ├── notifier.dart            # 接口定义
│   │   │   ├── ntfy_notifier.dart
│   │   │   ├── gotify_notifier.dart
│   │   │   └── email_notifier.dart      # 支持 SSL/TLS
│   │   ├── database/                    # 数据层
│   │   │   ├── database.dart            # AppDatabase（Drift 主类）
│   │   │   ├── database.g.dart          # Drift 代码生成产物
│   │   │   └── tables.dart              # 表定义
│   │   ├── scheduler/                   # 定时调度
│   │   │   └── scheduler.dart
│   │   ├── auth/                        # 认证
│   │   │   └── auth.dart
│   │   └── config/                      # 配置
│   │       └── config.dart
│   └── pubspec.yaml
├── frontend/                            # Flutter 前端
│   ├── lib/
│   │   ├── main.dart                    # 入口 + 主题管理 + 首次启动配置
│   │   ├── theme/
│   │   │   └── app_theme.dart           # 4 套皮肤（默认/海洋/森林/暗黑）
│   │   ├── models/                      # 数据模型
│   │   │   ├── software.dart
│   │   │   ├── version_history.dart
│   │   │   └── settings.dart
│   │   ├── services/
│   │   │   └── api_service.dart         # API 调用（超时、错误分类、401 检测）
│   │   ├── screens/
│   │   │   ├── public/                  # 公开页面（Web + Mobile 共用）
│   │   │   │   ├── software_list_page.dart    # 响应式网格/列表 + 下拉刷新
│   │   │   │   └── software_detail_page.dart  # 版本历史时间线
│   │   │   └── admin/                   # 管理后台（仅 Web）
│   │   │       ├── login_page.dart
│   │   │       ├── dashboard_page.dart  # 表格列表 + 状态图标
│   │   │       ├── software_form_page.dart   # 表单 + 官网自动识别
│   │   │       └── settings_page.dart
│   │   └── widgets/                     # 可复用组件
│   │       ├── version_badge.dart       # 版本差异状态（红/绿/黄）
│   │       ├── software_card.dart
│   │       └── filter_bar.dart          # 过滤（全部/有更新/待确认）
│   ├── android/
│   ├── ios/
│   ├── web/
│   └── pubspec.yaml
├── docs/                                # 文档
│   ├── decisions.md                     # 本文件：技术决策记录
│   ├── TODO.md                          # 开发计划（已完成项已打勾）
│   └── website/                         # Docusaurus 文档站点（待初始化）
├── Dockerfile                           # 多阶段构建（Dart + Flutter Web + distroless）
├── .dockerignore
├── .env.example                         # 环境变量模板
├── .gitignore                           # Dart + Flutter 混合
├── LICENSE
└── README.md
```

---

## 十一、版本对比语义

版本号按点分段数值对比，支持以下格式：

- `1.2.3` — 标准版本号
- `v1.2.3` — 带 v 前缀
- `1.2.3-beta.1` — 带预发布标记
- `20240601` — 日期版本号（按字符串对比）

对比规则（`check_handler.dart:_compareVersions`）：
1. 去除首尾空格和前导 `v` / `V`
2. 按 `.` 分段
3. 每段优先尝试数值比较，非数值段回退为字符串比较
4. 数值比较不相等即返回差异结果
5. 短版本号视为与长版本号前面部分比较（如 `1.2` vs `1.2.3` → 相等）
6. 完全无法解析时按字符串对比

---

## 十二、通知渠道限制

| 渠道 | 仅发送方 | 需要服务端 | 说明 |
|------|---------|-----------|------|
| ntfy | 是 | 否 | 推送到 ntfy.sh 或自建服务器，用户手机订阅即可接收 |
| Gotify | 是 | 需自建 | 推送到自建 Gotify 服务器，手机装 Gotify 客户端接收 |
| Email | 是 | 否 | 通过 SMTP 发送，用户邮箱接收 |
