package service

import (
	"context"
	"encoding/json"
	"fmt"
	"log"
	"time"

	"github.com/fengqi/dretion/dao"
	"github.com/fengqi/dretion/model"
)

type CheckService struct{}

type CheckResult struct {
	SoftwareID     int64  `json:"software_id"`
	Name           string `json:"name"`
	Cached         bool   `json:"cached"`
	LatestVersion  string `json:"latest_version,omitempty"`
	CurrentVersion string `json:"current_version,omitempty"`
	Error          string `json:"error,omitempty"`
}

func NewCheckService() *CheckService {
	return &CheckService{}
}

func (s *CheckService) CheckSingle(ctx context.Context, software *model.Software) *CheckResult {
	result := &CheckResult{
		SoftwareID: software.ID,
		Name:       software.Name,
	}

	settings, err := dao.GetSettings()
	if err != nil {
		log.Printf("[检测] 获取设置失败: %v", err)
		result.Error = fmt.Sprintf("获取设置失败: %v", err)
		return result
	}

	// 检测缓存：仅作用于远程最新版本获取，当前部署版本每次检测都重新获取
	if settings.CheckCacheMinutes > 0 && software.LastCheckedAt != "" && software.LatestVersion != "" {
		lastChecked, err := time.Parse(time.RFC3339, software.LastCheckedAt)
		if err != nil {
			log.Printf("[检测 %s] 最后检测时间解析失败: %v", software.LastCheckedAt, err)
		} else if time.Since(lastChecked) < time.Duration(settings.CheckCacheMinutes)*time.Minute {
			result.Cached = true
		}
	}

	var latestVersion string
	if result.Cached {
		latestVersion = software.LatestVersion
	} else {
		now := time.Now().Format(time.RFC3339)

		// 最新版本
		var checkCfg model.CheckConfig
		if software.CheckConfig != "" {
			if err := json.Unmarshal([]byte(software.CheckConfig), &checkCfg); err != nil {
				log.Printf("[检测 %s] 解析 check_config 失败: %v", software.Name, err)
			}
		}

		lv, err := fetchLatestVersion(ctx, software.CheckType, &checkCfg)
		if err != nil {
			result.Error = err.Error()
			log.Printf("[检测 %s] 最新版本获取失败: %v", software.Name, err)
			return result
		}
		latestVersion = CleanVersion(lv)

		// 只有最新版本相对当前记录发生变化时才写入
		if latestVersion != "" && (software.LatestVersion == "" || software.LatestVersion != latestVersion) {
			vh := &model.VersionHistory{
				SoftwareID: software.ID,
				Version:    latestVersion,
				Source:     software.CheckType,
			}
			if _, err := dao.CreateVersionHistory(vh); err != nil {
				log.Printf("[检测 %s] 写入版本历史失败: %v", software.Name, err)
			}
		}

		if err := dao.UpdateSoftwareLatestVersion(software.ID, latestVersion, now); err != nil {
			log.Printf("[检测 %s] 写入最新版本失败: %v", software.Name, err)
		}
		if err := dao.UpdateSoftwareCheckedAt(software.ID, now); err != nil {
			log.Printf("[检测 %s] 更新检测时间失败: %v", software.Name, err)
		}
	}
	result.LatestVersion = latestVersion

	// 当前版本：manual/agent 之外，每次检测都重新获取，不受缓存影响
	if software.CurrentVersionType != "manual" && software.CurrentVersionType != "agent" {
		if software.CurrentVersionConfig != "" {
			var curCfg model.CheckConfig
			if err := json.Unmarshal([]byte(software.CurrentVersionConfig), &curCfg); err != nil {
				log.Printf("[检测 %s] 解析 current_version_config 失败: %v", software.Name, err)
			}

			cv, cvErr := fetchCurrentVersion(ctx, software.CurrentVersionType, &curCfg)
			if cvErr != nil {
				log.Printf("[检测 %s] 当前版本获取失败: %v", software.Name, cvErr)
			} else {
				cv = CleanVersion(cv)
				software.CurrentVersion = cv
				result.CurrentVersion = cv
				if err := dao.UpdateSoftwareCurrentVersion(software.ID, cv); err != nil {
					log.Printf("[检测 %s] 更新当前版本失败: %v", software.Name, err)
				}
			}
		}
	} else {
		result.CurrentVersion = software.CurrentVersion
	}

	return result
}

func (s *CheckService) CheckAll(ctx context.Context, manual bool) []*CheckResult {
	list, err := dao.ListEnabledSoftware()
	if err != nil {
		log.Printf("查询启用的软件失败: %v", err)
		return nil
	}

	settings, err := dao.GetSettings()
	if err != nil {
		log.Printf("读取设置失败: %v", err)
	}

	results := make([]*CheckResult, 0, len(list))
	for i := range list {
		result := s.CheckSingle(ctx, &list[i])
		results = append(results, result)

		if !manual && settings != nil && !result.Cached && result.LatestVersion != "" && result.CurrentVersion != "" && result.LatestVersion != result.CurrentVersion && list[i].LatestVersion != result.LatestVersion && settings.NotifyChannel != "" {
			SendSoftwareUpdateNotification(result.Name, result.CurrentVersion, result.LatestVersion, settings.NotifyChannel, settings.NotifyConfig)
		}
	}
	return results
}

func ApplyExtractMode(input string, mode, regex, pipe string) (string, error) {
	if mode == "" {
		return input, nil
	}
	return ExtractVersion(input, ExtractConfig{Mode: mode, Regex: regex, Pipe: pipe})
}

func fetchLatestVersion(ctx context.Context, checkType string, cfg *model.CheckConfig) (string, error) {
	var raw string
	var err error
	switch checkType {
	case "github_release":
		raw, _, err = CheckGitHubRelease(ctx, cfg)
	case "api":
		raw, _, err = CheckAPI(ctx, cfg)
	case "html_scrape":
		raw, _, err = CheckHTMLScrape(ctx, cfg)
	default:
		return "", fmt.Errorf("不支持的检测类型: %s", checkType)
	}
	if err != nil {
		return "", err
	}

	return ApplyExtractMode(raw, cfg.ExtractMode, cfg.ExtractRegex, cfg.ExtractPipe)
}

func fetchCurrentVersion(ctx context.Context, currentVersionType string, cfg *model.CheckConfig) (string, error) {
	var raw string
	var err error
	switch currentVersionType {
	case "api":
		raw, _, err = CheckAPI(ctx, cfg)
	case "html_scrape":
		raw, _, err = CheckHTMLScrape(ctx, cfg)
	case "agent":
		return "", nil
	default:
		return "", fmt.Errorf("不支持的当前版本获取方式: %s", currentVersionType)
	}
	if err != nil {
		return "", err
	}

	return ApplyExtractMode(raw, cfg.ExtractMode, cfg.ExtractRegex, cfg.ExtractPipe)
}
