package service

import (
	"context"
	"fmt"
	"io"
	"log"
	"net/http"
	"strings"
	"time"

	"github.com/fengqi/dretion/dao"
	"github.com/fengqi/dretion/model"
)

type ctxKey string

const (
	ctxKeyUA     ctxKey = "user_agent"
	ctxKeyAccept ctxKey = "accept"
	ctxKeyLang   ctxKey = "accept_language"
)

func ContextWithBrowserHeaders(ctx context.Context, header http.Header) context.Context {
	ctx = context.WithValue(ctx, ctxKeyUA, header.Get("User-Agent"))
	ctx = context.WithValue(ctx, ctxKeyAccept, header.Get("Accept"))
	ctx = context.WithValue(ctx, ctxKeyLang, header.Get("Accept-Language"))
	return ctx
}

// FetchHTTP 统一的网络请求出口：版本检测（远程最新版 + 当前部署 api/html_scrape）和
// 通知推送都经由本函数发出。超时与重试次数从全局设置读取（http_timeout_seconds / http_retry_count）。
// 仅在未收到响应的网络错误（连接失败、超时等）时重试；收到 HTTP 响应后不重试，4xx/5xx 直接报错。
// 返回响应体和响应头（响应头供 api 类型的响应头提取使用，不需要时可忽略）。
func FetchHTTP(ctx context.Context, url, method, body string, auth *model.AuthConfig, extraHeaders map[string]string) ([]byte, http.Header, error) {
	if method == "" {
		method = "GET"
	}

	// 超时与重试从全局设置读取，读取失败时用默认值兜底
	timeout := 30 * time.Second
	retryCount := 0
	if settings, err := dao.GetSettings(); err == nil && settings != nil {
		if settings.HTTPTimeoutSeconds > 0 {
			timeout = time.Duration(settings.HTTPTimeoutSeconds) * time.Second
		}
		if settings.HTTPRetryCount > 0 {
			retryCount = settings.HTTPRetryCount
		}
	}

	client := &http.Client{Timeout: timeout}

	var lastErr error
	for attempt := 0; attempt <= retryCount; attempt++ {
		// 每次尝试都重建请求，请求体只能被读取一次
		var reqBody io.Reader
		if body != "" {
			reqBody = strings.NewReader(body)
		}
		req, err := http.NewRequestWithContext(ctx, method, url, reqBody)
		if err != nil {
			return nil, nil, fmt.Errorf("创建请求失败: %w", err)
		}

		// 基础默认值，被以下依次覆盖：实时浏览器头 > extraHeaders > auth
		req.Header.Set("User-Agent", "dretion/1.0")
		req.Header.Set("Accept", "*/*")

		// 从前端请求透传实时浏览器头（仅透传，不写死）
		for _, kv := range []struct {
			key ctxKey
			hd  string
		}{
			{ctxKeyUA, "User-Agent"},
			{ctxKeyAccept, "Accept"},
			{ctxKeyLang, "Accept-Language"},
		} {
			if v, ok := ctx.Value(kv.key).(string); ok && v != "" {
				req.Header.Set(kv.hd, v)
			}
		}

		// extraHeaders 优先级高于浏览器头（如 GitHub API 需固定 Accept）
		for k, v := range extraHeaders {
			req.Header.Set(k, v)
		}

		if auth != nil {
			switch auth.Type {
			case "basic":
				req.SetBasicAuth(auth.Username, auth.Password)
			case "bearer":
				req.Header.Set("Authorization", "Bearer "+auth.Token)
			case "header":
				if auth.Key != "" {
					req.Header.Set(auth.Key, auth.Value)
				}
			}
		}

		if body != "" && req.Header.Get("Content-Type") == "" {
			req.Header.Set("Content-Type", "application/json")
		}

		resp, err := client.Do(req)
		if err != nil {
			// 网络错误（连接失败、超时等），可重试
			lastErr = fmt.Errorf("请求失败: %w", err)
			if attempt < retryCount {
				log.Printf("[HTTP] 第 %d/%d 次请求失败，准备重试: %v", attempt+1, retryCount+1, err)
			}
			continue
		}

		respBody, err := io.ReadAll(resp.Body)
		resp.Body.Close()
		if err != nil {
			return nil, nil, fmt.Errorf("读取响应失败: %w", err)
		}

		// 4xx/5xx 统一视为失败；部分需要登录的页面会返回 403 的 HTML，也不能当作正常结果
		if resp.StatusCode >= 400 {
			return nil, resp.Header, fmt.Errorf("HTTP %d: %s", resp.StatusCode, string(respBody))
		}

		return respBody, resp.Header, nil
	}

	return nil, nil, lastErr
}
