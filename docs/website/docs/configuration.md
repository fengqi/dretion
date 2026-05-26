---
sidebar_position: 3
---

# 配置说明

## 环境变量

| 变量 | 必填 | 默认值 | 说明 |
|---|---|---|---|
| `DRETION_ADMIN_PASSWORD` | 是（二选一） | — | 管理员密码 |
| `DRETION_ADMIN_TOKEN` | 是（二选一） | — | 管理员静态 token |
| `DRETION_DATABASE_URL` | 否 | `sqlite:dretion.db` | 数据库连接串 |
| `DRETION_HOST` | 否 | `0.0.0.0` | 监听地址 |
| `DRETION_PORT` | 否 | `8080` | 监听端口 |
| `DRETION_DATA_DIR` | 否 | `.` | 数据目录 |

### 数据库连接串格式

```text
# SQLite（默认）
sqlite:dretion.db

# MySQL
mysql://user:password@host:3306/dretion

# PostgreSQL
postgres://user:password@host:5432/dretion
```

## 管理后台全局设置

登录管理后台后，可在设置页面配置：

### GitHub Token

填入 GitHub Personal Access Token，用于 GitHub Release 检测时绕过 API 频率限制（每小时 60 次 → 5000 次）。

Token 在全局生效，所有使用 GitHub Release 检测方式的软件自动共用此 Token。

### 检测间隔

可选值：1 小时 / 3 小时 / 6 小时 / 12 小时 / 24 小时

### 通知渠道

| 渠道 | 需要自建服务端 | 说明 |
|---|---|---|
| ntfy | 否 | 推送到 ntfy.sh 或自建服务器 |
| Gotify | 是 | 推送到自建 Gotify 服务器 |
| Email | 否 | 通过 SMTP 发送邮件 |

#### ntfy 配置

| 字段 | 说明 |
|---|---|
| 服务器地址 | `https://ntfy.sh` 或自建地址 |
| 主题 | 订阅的主题名称 |

#### Gotify 配置

| 字段 | 说明 |
|---|---|
| 服务器地址 | Gotify 服务器地址 |
| Token | Gotify 应用 Token |

#### Email 配置

| 字段 | 说明 |
|---|---|
| SMTP 服务器 | 例如 `smtp.example.com` |
| 端口 | 默认 `587`（STARTTLS）或 `465`（SSL） |
| 用户名 | SMTP 登录用户名 |
| 密码 | SMTP 登录密码 |
| 发件人地址 | 发件邮箱 |
| 收件人地址 | 通知接收邮箱 |
