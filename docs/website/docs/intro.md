---
sidebar_position: 1
---

# 介绍

**dretion** 是一个软件版本追新工具。录入你在用的软件，自动检测最新发布版本，与当前部署版本对比，差异时标记警示并推送通知。

## 功能

- **版本检测** — 支持 GitHub Release / HTTP API / HTML 页面抓取三种方式
- **版本提取** — JSONPath 从 API 响应提取、CSS Selector 从 HTML 提取
- **版本对比** — 自动对比当前版本与最新版本，差异时高亮标记
- **通知推送** — ntfy / Gotify / Email 三渠道，检测到新版本时自动通知
- **管理后台** — 增删改查软件、全局设置（GitHub Token、通知配置）
- **多端覆盖** — PC 浏览器（Web）+ 手机 App（Android / iOS），同一 Flutter 代码库
- **可自托管** — 支持 Docker 容器部署或裸机部署

## 技术栈

| 层 | 技术 |
|---|---|
| 前端 | Flutter（Web / Android / iOS） |
| 后端 | Dart + Shelf |
| 数据库 | SQLite（默认）/ MySQL / PostgreSQL（Drift ORM） |
| 部署 | Docker / 裸机 |
| CI/CD | GitHub Actions |
