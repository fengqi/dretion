package service

import (
	"context"
	"encoding/json"
	"fmt"
	"strings"

	"github.com/fengqi/dretion/dao"
)

func CheckGitHubRelease(ctx context.Context, checkConfig string) (string, error) {
	var cfg struct {
		Repo       string `json:"repo"`
		Expression string `json:"expression"`
	}
	if err := json.Unmarshal([]byte(checkConfig), &cfg); err != nil {
		return "", fmt.Errorf("解析 GitHub 配置失败: %w", err)
	}

	parts := strings.SplitN(cfg.Repo, "/", 2)
	if len(parts) != 2 {
		return "", fmt.Errorf("仓库格式无效: %s", cfg.Repo)
	}

	url := fmt.Sprintf("https://api.github.com/repos/%s/releases/latest", cfg.Repo)
	headers := map[string]string{
		"Accept":               "application/vnd.github+json",
		"X-GitHub-Api-Version": "2022-11-28",
	}

	settings, _ := dao.GetSettings()
	if settings != nil && settings.GitHubToken != nil && *settings.GitHubToken != "" {
		headers["Authorization"] = "Bearer " + *settings.GitHubToken
	}

	respBody, err := FetchHTTP(ctx, url, "GET", "", nil, headers)
	if err != nil {
		return "", fmt.Errorf("GitHub API 请求失败: %w", err)
	}

	var data interface{}
	if err := json.Unmarshal(respBody, &data); err != nil {
		return "", fmt.Errorf("解析 GitHub 响应失败: %w", err)
	}

	expression := cfg.Expression
	if expression == "" {
		expression = "$.tag_name"
	}

	return ExtractJSONPath(data, expression)
}

func CheckAPI(ctx context.Context, checkConfig string) (string, error) {
	var cfg struct {
		URL          string      `json:"url"`
		Method       string      `json:"method"`
		Expression   string      `json:"expression"`
		Body         string      `json:"body"`
		Auth         *AuthConfig `json:"auth"`
		ExtractMode  string      `json:"extract_mode"`
		ExtractRegex string      `json:"extract_regex"`
		ExtractPipe  string      `json:"extract_pipe"`
	}
	if err := json.Unmarshal([]byte(checkConfig), &cfg); err != nil {
		return "", fmt.Errorf("解析 API 配置失败: %w", err)
	}

	respBody, err := FetchHTTP(ctx, cfg.URL, cfg.Method, cfg.Body, cfg.Auth, nil)
	if err != nil {
		return "", fmt.Errorf("API 请求失败: %w", err)
	}

	text := string(respBody)
	if cfg.Expression != "" || cfg.ExtractMode == "" {
		expression := cfg.Expression
		if expression == "" {
			expression = "$.version"
		}
		var data interface{}
		if err := json.Unmarshal(respBody, &data); err != nil {
			if cfg.ExtractMode == "" {
				return "", fmt.Errorf("解析 API 响应失败: %w", err)
			}
		} else {
			text, _ = ExtractJSONPath(data, expression)
		}
	}

	if cfg.ExtractMode != "" {
		return ExtractVersion(text, ExtractConfig{
			Mode:  cfg.ExtractMode,
			Regex: cfg.ExtractRegex,
			Pipe:  cfg.ExtractPipe,
		})
	}

	return text, nil
}

func CheckHTMLScrape(ctx context.Context, checkConfig string) (string, error) {
	var cfg struct {
		URL          string      `json:"url"`
		Method       string      `json:"method"`
		Selector     string      `json:"selector"`
		Auth         *AuthConfig `json:"auth"`
		ExtractMode  string      `json:"extract_mode"`
		ExtractRegex string      `json:"extract_regex"`
		ExtractPipe  string      `json:"extract_pipe"`
	}
	if err := json.Unmarshal([]byte(checkConfig), &cfg); err != nil {
		return "", fmt.Errorf("解析 HTML 抓取配置失败: %w", err)
	}

	respBody, err := FetchHTTP(ctx, cfg.URL, cfg.Method, "", cfg.Auth, nil)
	if err != nil {
		return "", fmt.Errorf("HTML 页面请求失败: %w", err)
	}

	text := string(respBody)
	if cfg.Selector != "" {
		text, err = ExtractCSSSelector(text, cfg.Selector)
		if err != nil {
			return "", err
		}
	}

	if cfg.ExtractMode != "" {
		return ExtractVersion(text, ExtractConfig{
			Mode:  cfg.ExtractMode,
			Regex: cfg.ExtractRegex,
			Pipe:  cfg.ExtractPipe,
		})
	}

	return text, nil
}
