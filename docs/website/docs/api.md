---
sidebar_position: 5
---

# API 接口

## 基础

- 基础路径：`/api`
- 认证方式：`Authorization: Bearer <token>`
- 统一响应格式：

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

## 公开接口（无需认证）

### 软件列表

```http
GET /api/software?filter=all
```

| 参数 | 类型 | 说明 |
|---|---|---|
| `filter` | string | `all`（默认） / `outdated` / `untracked` |

#### 响应

```json
{
  "ok": true,
  "data": [
    {
      "id": 1,
      "name": "Nginx",
      "website": "https://nginx.org",
      "check_type": "github_release",
      "current_version": "1.24.0",
      "latest_version": "1.26.2",
      "last_checked_at": "2026-05-26T10:00:00Z",
      "latest_found_at": "2026-05-25T08:00:00Z",
      "enabled": true
    }
  ]
}
```

### 软件详情

```http
GET /api/software/:id
```

#### 响应

```json
{
  "ok": true,
  "data": {
    "id": 1,
    "name": "Nginx",
    "website": "https://nginx.org",
    "check_type": "github_release",
    "check_config": "{\"repo\":\"nginx/nginx\"}",
    "current_version": "1.24.0",
    "current_version_type": "manual",
    "latest_version": "1.26.2",
    "notify_channels": "[\"ntfy\"]",
    "last_checked_at": "2026-05-26T10:00:00Z",
    "latest_found_at": "2026-05-25T08:00:00Z",
    "history": [
      {
        "id": 1,
        "version": "1.26.2",
        "detected_at": "2026-05-25T08:00:00Z",
        "source": "github_release"
      }
    ]
  }
}
```

---

## 管理接口（需认证）

### 登录

```http
POST /api/admin/login
Content-Type: application/json

{"password": "your-password"}
```

#### 响应

```json
{
  "ok": true,
  "data": {"token": "base64-session-token"}
}
```

### 管理端软件列表

```http
GET /api/admin/software
Authorization: Bearer <token>
```

### 新增软件

```http
POST /api/admin/software
Authorization: Bearer <token>
Content-Type: application/json

{
  "name": "Nginx",
  "website": "https://nginx.org",
  "check_type": "github_release",
  "check_config": {"repo": "nginx/nginx"},
  "current_version": "1.24.0",
  "current_version_type": "manual",
  "notify_channels": ["ntfy", "gotify"]
}
```

### 编辑软件

```http
PUT /api/admin/software/:id
Authorization: Bearer <token>
Content-Type: application/json

{
  "name": "Nginx",
  "current_version": "1.26.0"
}
```

### 删除软件

```http
DELETE /api/admin/software/:id
Authorization: Bearer <token>
```

### 单条检测

```http
POST /api/admin/check/:id
Authorization: Bearer <token>
```

#### 响应

```json
{
  "ok": true,
  "data": {
    "checked": true,
    "version_found": "1.26.2",
    "current_version": "1.24.0",
    "is_different": true
  }
}
```

### 全部检测

```http
POST /api/admin/check-all
Authorization: Bearer <token>
```

### 获取设置

```http
GET /api/admin/settings
Authorization: Bearer <token>
```

### 更新设置

```http
PUT /api/admin/settings
Authorization: Bearer <token>
Content-Type: application/json

{
  "github_token": "ghp_xxxxxxxxxxxx",
  "check_interval_minutes": 360,
  "notify_config": {
    "ntfy": {"server": "https://ntfy.sh", "topic": "dretion"},
    "gotify": {"server": "https://gotify.example.com", "token": "xxx"}
  }
}
```
