---
sidebar_position: 6
---

# 生产部署

## Docker（推荐）

### 构建镜像

```bash
# 从项目根目录构建
docker build -t dretion-server:latest .
```

### 运行

```bash
docker run -d \
  --name dretion \
  -p 8080:8080 \
  -v $PWD/data:/data \
  -e DRETION_ADMIN_PASSWORD=your-password \
  -e DRETION_DATABASE_URL=sqlite:///data/dretion.db \
  dretion-server:latest
```

### 使用 Docker Compose

```yaml
version: '3'
services:
  dretion:
    image: ghcr.io/fengqi/dretion-server:latest
    ports:
      - "8080:8080"
    volumes:
      - ./data:/data
    environment:
      - DRETION_ADMIN_PASSWORD=your-password
      - DRETION_DATABASE_URL=sqlite:///data/dretion.db
    restart: unless-stopped
```

## 裸机部署

### 下载发布包

从 [GitHub Releases](https://github.com/fengqi/dretion/releases) 下载：

```
dretion-server-linux-x64    # 服务端二进制
web-build.tar.gz            # Flutter Web 前端
```

### 部署

```bash
# 解压前端
mkdir -p /opt/dretion/public
tar xzf web-build.tar.gz -C /opt/dretion/public

# 移动二进制
mv dretion-server-linux-x64 /opt/dretion/
chmod +x /opt/dretion/dretion-server-linux-x64

# 创建 systemd 服务
cat > /etc/systemd/system/dretion.service <<EOF
[Unit]
Description=dretion
After=network.target

[Service]
Type=simple
WorkingDirectory=/opt/dretion
Environment=DRETION_ADMIN_PASSWORD=your-password
ExecStart=/opt/dretion/dretion-server-linux-x64
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl enable dretion
systemctl start dretion
```

### 使用反向代理（Nginx）

```nginx
server {
    listen 80;
    server_name dretion.example.com;

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

## 注意事项

- **安全** — 务必设置 `DRETION_ADMIN_PASSWORD` 或 `DRETION_ADMIN_TOKEN`
- **数据持久化** — Docker 部署时需挂载数据卷，防止数据库文件丢失
- **定时检测** — 服务启动后按设定间隔自动检测，无需额外配置
- **端口** — 容器/服务监听 8080，可通过 `DRETION_PORT` 修改
