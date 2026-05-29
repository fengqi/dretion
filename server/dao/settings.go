package dao

import (
	"database/sql"
	"fmt"

	"github.com/fengqi/dretion/model"
)

func GetSettings() (*model.Settings, error) {
	query := `SELECT github_token, check_interval_minutes, check_cache_minutes, notify_config, agent_endpoint FROM settings WHERE id = 1`
	var s model.Settings
	err := GetDB().QueryRow(query).Scan(&s.GitHubToken, &s.CheckIntervalMinutes, &s.CheckCacheMinutes, &s.NotifyConfig, &s.AgentEndpoint)
	if err == sql.ErrNoRows {
		s.CheckIntervalMinutes = 360
		s.CheckCacheMinutes = 10
		s.NotifyConfig = "{}"
		return &s, nil
	}
	if err != nil {
		return nil, fmt.Errorf("查询设置失败: %w", err)
	}
	return &s, nil
}

func UpdateSettings(s *model.Settings) error {
	_, err := GetDB().Exec(
		`UPDATE settings SET github_token = ?, check_interval_minutes = ?, check_cache_minutes = ?, notify_config = ?, agent_endpoint = ? WHERE id = 1`,
		s.GitHubToken, s.CheckIntervalMinutes, s.CheckCacheMinutes, s.NotifyConfig, s.AgentEndpoint,
	)
	if err != nil {
		return fmt.Errorf("更新设置失败: %w", err)
	}
	return nil
}
