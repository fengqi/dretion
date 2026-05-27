.PHONY: dev server web build-web build-server docker-build docker-run help

dev:  ## 同时启动后端和前端（开发模式）
	@trap 'kill 0' EXIT; \
	$(MAKE) server & \
	$(MAKE) web & \
	wait

server:  ## 启动 Go 后端
	cd server && go run .

web:  ## 启动 React 前端（热重载）
	cd web && npm run dev

build-web:  ## 构建 React 前端生产版本
	cd web && npm run build

build-server:  ## 编译 Go 后端二进制
	cd server && go build -o /tmp/dretion-server

docker-build:  ## 构建 Docker 镜像
	docker build -t dretion:latest .

docker-run:  ## 运行 Docker 容器
	docker run -d --name dretion -p 8080:8080 \
		-v $$PWD/data:/data \
		-e DRETION_ADMIN_PASSWORD=dev \
		dretion:latest

help:  ## 显示帮助
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'
