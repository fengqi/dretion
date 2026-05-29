package service

import (
	"bytes"
	"fmt"
	"os/exec"
	"regexp"
	"strings"
)

type ExtractConfig struct {
	Mode  string `json:"extract_mode"`
	Regex string `json:"extract_regex"`
	Pipe  string `json:"extract_pipe"`
}

func ExtractVersion(rawOutput string, cfg ExtractConfig) (string, error) {
	switch cfg.Mode {
	case "regex":
		if cfg.Regex == "" {
			return strings.TrimSpace(rawOutput), nil
		}
		re, err := regexp.Compile(cfg.Regex)
		if err != nil {
			return "", fmt.Errorf("正则编译失败: %w", err)
		}
		matches := re.FindStringSubmatch(rawOutput)
		if len(matches) == 0 {
			return "", fmt.Errorf("正则未匹配到结果")
		}
		if len(matches) > 1 && matches[1] != "" {
			return strings.TrimSpace(matches[1]), nil
		}
		return strings.TrimSpace(matches[0]), nil

	case "pipe":
		if cfg.Pipe == "" {
			return strings.TrimSpace(rawOutput), nil
		}
		cmd := exec.Command("sh", "-c", cfg.Pipe)
		cmd.Stdin = bytes.NewBufferString(rawOutput)
		out, err := cmd.CombinedOutput()
		if err != nil {
			return "", fmt.Errorf("管道执行失败: %w\nstderr: %s", err, string(out))
		}
		return strings.TrimSpace(string(out)), nil

	default:
		return strings.TrimSpace(rawOutput), nil
	}
}
