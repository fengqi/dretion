package service

import (
	"context"
	"encoding/json"
	"fmt"
	"strings"

	"github.com/fengqi/dretion/dao"
	"github.com/fengqi/dretion/model"
)

func CheckGitHubRelease(ctx context.Context, cfg *model.CheckConfig) (result, rawOutput string, err error) {
	parts := strings.SplitN(cfg.Repo, "/", 2)
	if len(parts) != 2 {
		return "", "", fmt.Errorf("仓库格式无效: %s", cfg.Repo)
	}

	headers := map[string]string{
		"Accept":               "application/vnd.github+json",
		"X-GitHub-Api-Version": "2022-11-28",
	}

	settings, _ := dao.GetSettings()
	if settings != nil && settings.GitHubToken != "" {
		headers["Authorization"] = "Bearer " + settings.GitHubToken
	}

	// 先取 releases/latest；若仓库没有 release 则回退到 tags
	url := fmt.Sprintf("https://api.github.com/repos/%s/releases/latest", cfg.Repo)
	usingTags := false
	respBody, _, err := FetchHTTP(ctx, url, "GET", "", nil, headers)
	if err != nil && strings.Contains(err.Error(), "HTTP 404") {
		usingTags = true
		url = fmt.Sprintf("https://api.github.com/repos/%s/tags?per_page=1", cfg.Repo)
		respBody, _, err = FetchHTTP(ctx, url, "GET", "", nil, headers)
	}
	if err != nil {
		return "", "", fmt.Errorf("GitHub API 请求失败: %w", err)
	}

	rawOutput = string(respBody)

	var data interface{}
	if err := json.Unmarshal(respBody, &data); err != nil {
		return "", rawOutput, fmt.Errorf("解析 GitHub 响应失败: %w", err)
	}

	expression := cfg.Expression
	if expression == "" {
		if usingTags {
			expression = "$[0].name"
		} else {
			expression = "$.tag_name"
		}
	}

	result, err = ExtractJSONPath(data, expression)
	return result, rawOutput, err
}

func CheckAPI(ctx context.Context, cfg *model.CheckConfig) (result, rawOutput string, err error) {
	respBody, respHeader, err := FetchHTTP(ctx, cfg.URL, cfg.Method, cfg.Body, cfg.Auth, nil)
	if err != nil {
		return "", "", fmt.Errorf("API 请求失败: %w", err)
	}

	rawOutput = string(respBody)

	// 指定了响应头字段时，直接取响应头的值，跳过 body 的 JSONPath 提取
	if cfg.Header != "" {
		text := respHeader.Get(cfg.Header)
		if text == "" {
			return "", rawOutput, fmt.Errorf("响应头中不存在字段: %s", cfg.Header)
		}
		return text, rawOutput, nil
	}

	text := rawOutput
	if cfg.Expression != "" || cfg.ExtractMode == "" {
		expression := cfg.Expression
		if expression == "" {
			expression = "$.version"
		}
		var data interface{}
		if err := json.Unmarshal(respBody, &data); err != nil {
			if cfg.ExtractMode == "" {
				return "", rawOutput, fmt.Errorf("解析 API 响应失败: %w", err)
			}
		} else {
			text, _ = ExtractJSONPath(data, expression)
		}
	}

	return text, rawOutput, nil
}

func CheckHTMLScrape(ctx context.Context, cfg *model.CheckConfig) (result, rawOutput string, err error) {
	respBody, _, err := FetchHTTP(ctx, cfg.URL, cfg.Method, "", cfg.Auth, nil)
	if err != nil {
		return "", "", fmt.Errorf("HTML 页面请求失败: %w", err)
	}

	rawOutput = string(respBody)

	text := rawOutput
	if cfg.Selector != "" {
		text, err = ExtractCSSSelector(text, cfg.Selector)
		if err != nil {
			return "", rawOutput, err
		}
	}

	return text, rawOutput, nil
}
