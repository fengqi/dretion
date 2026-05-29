//go:build !noweb

package main

import (
	"embed"
	"io/fs"
	"net/http"
)

//go:embed public/*
var publicFS embed.FS

func webHandler() http.Handler {
	sub, err := fs.Sub(publicFS, "public")
	if err != nil {
		return nil
	}

	fileServer := http.FileServer(http.FS(sub))

	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		path := r.URL.Path
		if path == "/" {
			fileServer.ServeHTTP(w, r)
			return
		}

		// 检查文件是否存在于嵌入的 FS 中
		f, err := sub.Open(path[1:])
		if err == nil {
			f.Close()
			fileServer.ServeHTTP(w, r)
			return
		}

		// 不存在则 fallback 到 index.html（SPA 路由）
		r.URL.Path = "/"
		fileServer.ServeHTTP(w, r)
	})
}
