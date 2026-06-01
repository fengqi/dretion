# Stage 1: Build React web frontend
FROM node:22-alpine AS web-builder
WORKDIR /build
COPY web/package.json web/package-lock.json ./
RUN npm ci
COPY web/ .
RUN npm run build

# Stage 2: Build Go server with embedded web
FROM golang:1.26-alpine AS builder
WORKDIR /build
COPY server/go.mod server/go.sum ./
RUN go mod download
COPY server/ .
COPY --from=web-builder /build/dist ./public
RUN CGO_ENABLED=0 go build -o dretion .

# Stage 3: Minimal runtime image
FROM alpine:3.21
WORKDIR /app
COPY --from=builder /build/dretion .
ENV DRETION_DATA_DIR=/data
VOLUME /data
EXPOSE 8080
CMD ["./dretion"]
