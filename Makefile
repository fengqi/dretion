.PHONY: dev server server-watch web build-web docker-build docker-run docs

dev:  ## 同时启动后端和 Flutter Web（前端热重载）
	@trap 'kill 0' EXIT; \
	$(MAKE) server & \
	$(MAKE) web & \
	wait

server:  ## 启动后端服务
	cd backend && DRETION_ADMIN_PASSWORD=dev dart run bin/server.dart

server-watch:  ## 后端代码变更后自动重启（需要 watchexec）
	cd backend && DRETION_ADMIN_PASSWORD=dev watchexec --restart --exts dart -- dart run bin/server.dart

web:  ## 启动 Flutter Web 开发模式（热重载）
	cd frontend && flutter run -d chrome

build-web:  ## 构建 Flutter Web 生产版本
	cd frontend && flutter build web --release

build-server:  ## 编译后端二进制
	cd backend && dart compile exe bin/server.dart -o /tmp/dretion-server

docker-build:  ## 构建 Docker 镜像
	docker build -t dretion-server:latest .

docker-run:  ## 运行 Docker 容器
	docker run -d --name dretion -p 8080:8080 \
		-v $$PWD/data:/data \
		-e DRETION_ADMIN_PASSWORD=dev \
		dretion-server:latest

docs:  ## 启动文档站点
	cd docs/website && npm start

.PHONY: help
help:  ## 显示帮助
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'
