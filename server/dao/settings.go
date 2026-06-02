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
		CheckIntervalMinutes: 360,
		CheckCacheMinutes:    10,
		PageSize:             10,
		NotifyConfig:         "{}",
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
		case "agent_endpoint":
			s.AgentEndpoint = value
		case "agent_report_frequency":
			s.AgentReportFrequency = value
		case "page_size":
			if v, err := cast.ToIntE(value); err == nil && v > 0 {
				s.PageSize = v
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

	upsert := func(key, value string) {
		tx.Exec("INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)", key, value)
	}

	upsert("github_token", s.GitHubToken)
	upsert("check_interval_minutes", cast.ToString(s.CheckIntervalMinutes))
	upsert("check_cache_minutes", cast.ToString(s.CheckCacheMinutes))
	upsert("notify_config", s.NotifyConfig)
	upsert("agent_endpoint", s.AgentEndpoint)
	upsert("agent_report_frequency", s.AgentReportFrequency)
	upsert("page_size", cast.ToString(s.PageSize))

	return tx.Commit()
}
