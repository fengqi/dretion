package controller

import (
	"encoding/json"
	"io"
	"net/http"

	"github.com/fengqi/dretion/dao"
	"github.com/fengqi/dretion/model"
)

type SettingsController struct{}

func (c *SettingsController) Get(w http.ResponseWriter, _ *http.Request) {
	settings, err := dao.GetSettings()
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}

	writeJSON(w, http.StatusOK, settings)
}

func (c *SettingsController) Update(w http.ResponseWriter, r *http.Request) {
	body, err := io.ReadAll(r.Body)
	if err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	var rawFields map[string]interface{}
	if err := json.Unmarshal(body, &rawFields); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	var req model.Settings
	if err := json.Unmarshal(body, &req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	existing, err := dao.GetSettings()
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}

	// 只更新请求中显式传递的字段，保留已有值
	if _, ok := rawFields["github_token"]; ok {
		existing.GitHubToken = req.GitHubToken
	}
	if _, ok := rawFields["check_interval_minutes"]; ok {
		if req.CheckIntervalMinutes <= 0 {
			existing.CheckIntervalMinutes = 1440
		} else {
			existing.CheckIntervalMinutes = req.CheckIntervalMinutes
		}
	}
	if _, ok := rawFields["check_cache_minutes"]; ok {
		if req.CheckCacheMinutes <= 0 {
			existing.CheckCacheMinutes = 10
		} else {
			existing.CheckCacheMinutes = req.CheckCacheMinutes
		}
	}
	if _, ok := rawFields["page_size"]; ok {
		existing.PageSize = req.PageSize
	}
	if _, ok := rawFields["http_timeout_seconds"]; ok {
		if req.HTTPTimeoutSeconds <= 0 {
			existing.HTTPTimeoutSeconds = 30
		} else {
			existing.HTTPTimeoutSeconds = req.HTTPTimeoutSeconds
		}
	}
	if _, ok := rawFields["http_retry_count"]; ok {
		if req.HTTPRetryCount < 0 {
			existing.HTTPRetryCount = 0
		} else {
			existing.HTTPRetryCount = req.HTTPRetryCount
		}
	}
	if _, ok := rawFields["notify_config"]; ok {
		if req.NotifyConfig == "" {
			existing.NotifyConfig = "{}"
		} else {
			existing.NotifyConfig = req.NotifyConfig
		}
	}
	if _, ok := rawFields["notify_channel"]; ok {
		existing.NotifyChannel = req.NotifyChannel
	}
	if _, ok := rawFields["agent_endpoint"]; ok {
		existing.AgentEndpoint = req.AgentEndpoint
	}
	if _, ok := rawFields["agent_report_frequency"]; ok {
		existing.AgentReportFrequency = req.AgentReportFrequency
	}

	if err := dao.UpdateSettings(existing); err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}

	settings, _ := dao.GetSettings()
	writeJSON(w, http.StatusOK, settings)
}
