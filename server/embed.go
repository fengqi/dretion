//go:build !noweb

package main

import (
	"embed"
	"net/http"
)

//go:embed public/*
var publicFS embed.FS

func webHandler() http.Handler {
	// 检查是否包含 index.html，区分纯 API 和带前端的模式
	f, err := publicFS.Open("public/index.html")
	if err != nil {
		return nil
	}
	f.Close()
	return http.FileServer(http.FS(publicFS))
}
