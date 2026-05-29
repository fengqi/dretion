package service

import (
	"context"
	"fmt"
	"io"
	"net/http"
	"strings"
	"time"
)

type AuthConfig struct {
	Type     string `json:"type"`
	Username string `json:"username,omitempty"`
	Password string `json:"password,omitempty"`
	Token    string `json:"token,omitempty"`
	Key      string `json:"key,omitempty"`
	Value    string `json:"value,omitempty"`
}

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

func FetchHTTP(ctx context.Context, url, method, body string, auth *AuthConfig, extraHeaders map[string]string) ([]byte, error) {
	if method == "" {
		method = "GET"
	}

	var reqBody io.Reader
	if body != "" {
		reqBody = strings.NewReader(body)
	}

	req, err := http.NewRequestWithContext(ctx, method, url, reqBody)
	if err != nil {
		return nil, fmt.Errorf("创建请求失败: %w", err)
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

	client := &http.Client{Timeout: 30 * time.Second}
	resp, err := client.Do(req)
	if err != nil {
		return nil, fmt.Errorf("请求失败: %w", err)
	}
	defer resp.Body.Close()

	respBody, err := io.ReadAll(resp.Body)
	if err != nil {
		return nil, fmt.Errorf("读取响应失败: %w", err)
	}

	if resp.StatusCode >= 400 {
		return nil, fmt.Errorf("HTTP %d: %s", resp.StatusCode, string(respBody))
	}

	return respBody, nil
}
