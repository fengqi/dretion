---
sidebar_position: 2
---

# 安装部署

## 前置要求

- **Docker 部署**: 需要 Docker 24+
- **裸机部署**: 需要 Linux amd64 环境
- **开发环境**: Flutter SDK 3.41+、Dart SDK 3.11+

---

## Docker 部署（推荐）

```bash
# 拉取镜像
docker pull ghcr.io/fengqi/dretion-server:latest

# 运行
docker run -d \
  --name dretion \
  -p 8080:8080 \
  -v $PWD/data:/data \
  -e DRETION_ADMIN_PASSWORD=your-password \
  ghcr.io/fengqi/dretion-server:latest
```

容器内 8080 端口同时提供：
- REST API（`/api/...`）
- Flutter Web 前端（`/`）
- 管理后台（`/admin/...`）

### 使用 PostgreSQL / MySQL

```bash
docker run -d \
  --name dretion \
  -p 8080:8080 \
  -e DRETION_DATABASE_URL=postgres://user:pass@host:5432/dretion \
  -e DRETION_ADMIN_PASSWORD=your-password \
  ghcr.io/fengqi/dretion-server:latest
```

---

## 裸机部署

从 [GitHub Releases](https://github.com/fengqi/dretion/releases) 下载对应平台的二进制和前端静态文件：

```bash
# 下载服务端二进制
wget https://github.com/fengqi/dretion/releases/download/v0.1.0/dretion-server-linux-x64
chmod +x dretion-server-linux-x64

# 下载 Web 前端
wget https://github.com/fengqi/dretion/releases/download/v0.1.0/web-build.tar.gz
tar xzf web-build.tar.gz

# 启动
DRETION_ADMIN_PASSWORD=your-password ./dretion-server-linux-x64
```

---

## 移动端 App

从 GitHub Releases 下载 APK（Android）或自行构建 iOS 版本：

```bash
# Android
wget https://github.com/fengqi/dretion/releases/download/v0.1.0/app-release.apk

# iOS（需要 macOS + Xcode）
cd frontend
flutter build ios --release --no-codesign
```

iOS 构建为 unsigned，需自行签名后方可安装到真机。
