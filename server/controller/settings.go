package controller

import (
	"encoding/json"
	"net/http"

	"github.com/fengqi/dretion/dao"
	"github.com/fengqi/dretion/model"
)

type SettingsController struct{}

func (c *SettingsController) Get(w http.ResponseWriter, r *http.Request) {
	settings, err := dao.GetSettings()
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}

	writeJSON(w, http.StatusOK, settings)
}

func (c *SettingsController) Update(w http.ResponseWriter, r *http.Request) {
	var req model.Settings
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	if req.CheckIntervalMinutes <= 0 {
		req.CheckIntervalMinutes = 360
	}
	if req.CheckCacheMinutes <= 0 {
		req.CheckCacheMinutes = 10
	}
	if req.NotifyConfig == "" {
		req.NotifyConfig = "{}"
	}

	if err := dao.UpdateSettings(&req); err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}

	settings, _ := dao.GetSettings()
	writeJSON(w, http.StatusOK, settings)
}
