# dretion 开发计划

> 软件版本追新工具 — PC 网页 + 管理后台 + 手机端

---

## Phase 1: 项目脚手架

- [x] 初始化 `backend/` — `dart create server`
- [x] 初始化 `frontend/` — Flutter 项目（Web + Android + iOS）
- [x] 更新根目录 `.gitignore`（Dart + Flutter + 构建产物）
- [x] 创建 `.env.example`（环境变量模板）
- [x] 创建 `Dockerfile`（多阶段构建）
- [x] 创建 `.github/workflows/release.yml`（CI/CD）
- [ ] 初始化 `docs/website/` — Docusaurus 站点

## Phase 2: 后端 — 基础设施

- [x] `lib/config/config.dart` — 环境变量 / 配置文件读取
- [x] `lib/database/database.dart` — Drift ORM 初始化（SQLite / MySQL / PostgreSQL）
- [x] `lib/database/tables.dart` — 表定义（software_entries, version_history, settings）
- [x] `lib/auth/auth.dart` — 单用户认证（密码 + token 双模式）
- [x] `lib/api/router.dart` — 路由注册
- [x] `bin/server.dart` — 服务入口（启动、优雅关闭）

## Phase 3: 后端 — 检测引擎

- [x] `lib/checker/checker.dart` — Checker 接口定义
- [x] `lib/checker/github_checker.dart` — GitHub Release API 检测
- [x] `lib/checker/api_checker.dart` — 通用 HTTP API 检测
- [x] `lib/checker/html_checker.dart` — HTML 页面抓取检测
- [x] `lib/extractor/extractor.dart` — Extractor 接口定义
- [x] `lib/extractor/json_path_extractor.dart` — JSONPath 提取版本号
- [x] `lib/extractor/css_selector_extractor.dart` — CSS Selector 提取版本号

## Phase 4: 后端 — 通知与调度

- [x] `lib/notifier/notifier.dart` — Notifier 接口定义
- [x] `lib/notifier/ntfy_notifier.dart` — ntfy 推送通知
- [x] `lib/notifier/gotify_notifier.dart` — Gotify 推送通知
- [x] `lib/notifier/email_notifier.dart` — SMTP 邮件通知（支持 SSL）
- [x] `lib/scheduler/scheduler.dart` — 内置定时调度器

## Phase 5: 后端 — API 路由

- [x] `lib/api/software_handler.dart` — 公开软件列表 / 详情接口
- [x] `lib/api/admin_handler.dart` — 管理后台增删改查接口
- [x] `lib/api/settings_handler.dart` — 全局设置接口
- [x] `lib/api/check_handler.dart` — 手动触发检测接口
- [x] `lib/api/auth_handler.dart` — 登录接口

## Phase 6: 后端 — 核心逻辑串联

- [x] 检测流程：checker → extractor → 版本对比
- [x] 差异检测：新版本更替时写入 version_history
- [x] 通知触发：检测到差异时推送已勾选的通知渠道
- [x] 全局 GitHub Token 自动注入
- [x] 官网自动识别 GitHub 仓库地址
- [x] 版本对比函数（按点分段数值比较，非数值段回退字符串比较）
- [x] 调度器走直接函数调用，不走 HTTP 回环

## Phase 7: 前端 — 基础设施

- [x] Flutter 主题系统（4 套皮肤：默认蓝灰 / 海洋 / 森林 / 暗黑）
- [x] API 服务层封装（http 请求 + 超时 + 错误分类）
- [x] 路由系统（公开区 / 管理区）

## Phase 8: 前端 — 公开页面

- [x] `public/software_list_page.dart` — 软件列表（Web 网格 / 手机单列 + 下拉刷新）
- [x] `public/software_detail_page.dart` — 软件详情（版本历史时间线）

## Phase 9: 前端 — 管理后台

- [x] `admin/login_page.dart` — 登录页面（密码输入 + token 持久化）
- [x] `admin/dashboard_page.dart` — 后台仪表盘（表格列表 + 状态图标）
- [x] `admin/software_form_page.dart` — 新增 / 编辑软件（官网自动识别 GitHub）
- [x] `admin/settings_page.dart` — 全局设置（Token / 通知渠道 ntfy/Gotify/Email）

## Phase 10: 前端 — 公共组件

- [x] `widgets/version_badge.dart` — 版本差异状态标记组件（红 / 绿 / 黄）
- [x] `widgets/software_card.dart` — 软件卡片组件
- [x] `widgets/filter_bar.dart` — 顶部过滤栏（全部 / 有更新 / 待确认）
- [x] 首次启动服务器地址配置对话框
- [x] 统一错误处理（ApiException / NetworkException，401 自动跳登录）

## Phase 11: 文档

- [ ] `docs/website/` — Docusaurus 站点初始化
- [ ] `docs/website/docs/intro.md` — 项目介绍
- [ ] `docs/website/docs/installation.md` — 安装部署
- [ ] `docs/website/docs/configuration.md` — 配置说明
- [ ] `docs/website/docs/usage.md` — 使用指南
- [ ] `docs/website/docs/api.md` — API 接口文档
- [ ] `docs/website/docs/deployment.md` — 生产部署（Docker / 裸机）
- [ ] `docs/website/docs/development.md` — 本地开发指南

## Phase 12: CI/CD 与部署

- [ ] GitHub Actions release 流程完整调试通过
- [ ] Docker 镜像构建验证
- [ ] Android APK 构建验证
- [ ] iOS (unsigned) 构建验证
- [ ] 打 tag 发布完整流程走通
