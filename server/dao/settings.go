package dao

import (
	"fmt"

	"github.com/fengqi/dretion/model"
	"github.com/spf13/cast"
)

func GetSettings() (*model.Settings, error) {
	rows, err := GetDB().Query("SELECT key, value FROM settings")
	if err != nil {
		return nil, fmt.Errorf("查询设置失败: %w", err)
	}
	defer rows.Close()

	s := &model.Settings{
		CheckIntervalMinutes: 1440,
		CheckCacheMinutes:    10,
		PageSize:             10,
		HTTPTimeoutSeconds:   30,
		HTTPRetryCount:       0,
		NotifyConfig:         "{}",
		NotifyChannel:        "",
	}

	for rows.Next() {
		var key, value string
		if err := rows.Scan(&key, &value); err != nil {
			return nil, fmt.Errorf("读取设置行失败: %w", err)
		}
		switch key {
		case "github_token":
			s.GitHubToken = value
		case "check_interval_minutes":
			if v, err := cast.ToIntE(value); err == nil {
				s.CheckIntervalMinutes = v
			}
		case "check_cache_minutes":
			if v, err := cast.ToIntE(value); err == nil {
				s.CheckCacheMinutes = v
			}
		case "notify_config":
			s.NotifyConfig = value
		case "notify_channel":
			s.NotifyChannel = value
		case "agent_endpoint":
			s.AgentEndpoint = value
		case "agent_report_frequency":
			s.AgentReportFrequency = value
		case "page_size":
			if v, err := cast.ToIntE(value); err == nil && v > 0 {
				s.PageSize = v
			}
		case "http_timeout_seconds":
			if v, err := cast.ToIntE(value); err == nil && v > 0 {
				s.HTTPTimeoutSeconds = v
			}
		case "http_retry_count":
			if v, err := cast.ToIntE(value); err == nil && v >= 0 {
				s.HTTPRetryCount = v
			}
		}
	}

	return s, rows.Err()
}

func UpdateSettings(s *model.Settings) error {
	tx, err := GetDB().Begin()
	if err != nil {
		return fmt.Errorf("开启事务失败: %w", err)
	}
	defer tx.Rollback()

	upsert := func(key, value string) error {
		_, err := tx.Exec("INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)", key, value)
		return err
	}

	if err := upsert("github_token", s.GitHubToken); err != nil {
		return err
	}
	if err := upsert("check_interval_minutes", cast.ToString(s.CheckIntervalMinutes)); err != nil {
		return err
	}
	if err := upsert("check_cache_minutes", cast.ToString(s.CheckCacheMinutes)); err != nil {
		return err
	}
	if err := upsert("notify_config", s.NotifyConfig); err != nil {
		return err
	}
	if err := upsert("notify_channel", s.NotifyChannel); err != nil {
		return err
	}
	if err := upsert("agent_endpoint", s.AgentEndpoint); err != nil {
		return err
	}
	if err := upsert("agent_report_frequency", s.AgentReportFrequency); err != nil {
		return err
	}
	if err := upsert("page_size", cast.ToString(s.PageSize)); err != nil {
		return err
	}
	if err := upsert("http_timeout_seconds", cast.ToString(s.HTTPTimeoutSeconds)); err != nil {
		return err
	}
	if err := upsert("http_retry_count", cast.ToString(s.HTTPRetryCount)); err != nil {
		return err
	}

	return tx.Commit()
}
