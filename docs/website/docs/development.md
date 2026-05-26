---
sidebar_position: 7
---

# 本地开发

## 环境要求

- Flutter SDK ≥ 3.41
- Dart SDK ≥ 3.11
- Node.js ≥ 18（用于 Docusaurus 文档）

## 项目结构

```
dretion/
├── backend/          # Dart 后端（Shelf）
├── frontend/         # Flutter 前端
├── docs/website/     # Docusaurus 文档站点
├── Dockerfile        # 多阶段构建
└── .github/          # CI/CD
```

## 启动开发环境

### 1. 启动后端

```bash
cd backend

# 安装依赖（首次或 pubspec.yaml 变更后）
dart pub get

# 运行 Drift 代码生成（tables.dart 变更后）
dart run build_runner build

# 启动服务
DRETION_ADMIN_PASSWORD=dev dart run bin/server.dart
```

服务默认监听 `http://localhost:8080`。

### 2. 构建前端

```bash
cd frontend

# 安装依赖
flutter pub get

# 构建 Web 版本
flutter build web --release

# 或启动开发模式（需要浏览器）
flutter run -d chrome
```

开发模式使用 `flutter run -d chrome` 时，需在 Web 前端的首次启动配置对话框中设置 API 地址为 `http://localhost:8080`。

### 3. 文档站点

```bash
cd docs/website

npm install
npm run start     # 本地预览 http://localhost:3000
npm run build     # 构建生产版本
```

## 数据库

### SQLite（开发默认）

首次启动后端时自动创建 `backend/dretion.db`。

### 切换其他数据库

```bash
# MySQL
DRETION_DATABASE_URL=mysql://root:password@localhost:3306/dretion dart run bin/server.dart

# PostgreSQL
DRETION_DATABASE_URL=postgres://user:password@localhost:5432/dretion dart run bin/server.dart
```

## 测试

```bash
# 后端
cd backend
dart test

# 前端
cd frontend
flutter test
```

## 发布构建

打标签触发 GitHub Actions 自动构建：

```bash
git tag v0.1.0
git push origin v0.1.0
```

构建产物包括：
- Docker 镜像（推送至 GHCR）
- Linux amd64 服务端二进制
- Flutter Web 前端
- Android APK
- iOS 构建（unsigned）
