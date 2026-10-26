package controller

import (
	"crypto/sha1"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"strings"

	"github.com/fengqi/dretion/dao"
	"github.com/fengqi/dretion/model"
	"github.com/fengqi/dretion/service"
	"github.com/go-chi/chi/v5"
	"github.com/spf13/cast"
)

// agentFullConfig 是 current_version_config 的完整结构

// agentFullConfig 是 current_version_config 的完整结构
type agentFullConfig struct {
	Command      string `json:"command"`
	OutputSource string `json:"output_source"`
	ExtractMode  string `json:"extract_mode"`
	ExtractRegex string `json:"extract_regex"`
	ExtractPipe  string `json:"extract_pipe"`
}

// reportVersionRequest 是 report 接口的请求体
type reportVersionRequest struct {
	Version      string `json:"version"`
	RawOutput    string `json:"raw_output"`
	RawOutputB64 string `json:"raw_output_base64"`
}

// extractTestRequest 是 extract-test 和 agent-script/test 的通用请求体
type extractTestRequest struct {
	RawOutput    string `json:"raw_output"`
	ExtractMode  string `json:"extract_mode"`
	ExtractRegex string `json:"extract_regex"`
	ExtractPipe  string `json:"extract_pipe"`
}

type SoftwareController struct {
	AdminToken string
}

func (c *SoftwareController) List(w http.ResponseWriter, r *http.Request) {
	q := r.URL.Query().Get("q")
	status := r.URL.Query().Get("status")

	page := 1
	if p := r.URL.Query().Get("page"); p != "" {
		if v, err := cast.ToIntE(p); err == nil && v > 0 {
			page = v
		}
	}

	pageSize := 10
	if ps := r.URL.Query().Get("page_size"); ps != "" {
		if v, err := cast.ToIntE(ps); err == nil && v > 0 {
			pageSize = v
		}
	} else if settings, err := dao.GetSettings(); err == nil && settings.PageSize > 0 {
		pageSize = settings.PageSize
	}

	list, total, err := dao.ListSoftware(q, status, page, pageSize)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}
	if list == nil {
		list = []model.Software{}
	}

	writeJSON(w, http.StatusOK, model.PaginatedSoftware{
		Items:    list,
		Total:    total,
		Page:     page,
		PageSize: pageSize,
	})
}

func (c *SoftwareController) Get(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	software, err := dao.GetSoftwareByID(id)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}
	if software == nil {
		writeError(w, http.StatusNotFound, "NOT_FOUND", "软件不存在")
		return
	}

	writeJSON(w, http.StatusOK, software)
}

func (c *SoftwareController) VersionHistory(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	list, err := dao.ListVersionHistoryBySoftwareID(id)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}
	if list == nil {
		list = []model.VersionHistory{}
	}

	writeJSON(w, http.StatusOK, list)
}

func (c *SoftwareController) Create(w http.ResponseWriter, r *http.Request) {
	var req model.Software
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	if strings.TrimSpace(req.Name) == "" {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "软件名称不能为空")
		return
	}
	if req.CheckType == "" {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "检测方式不能为空")
		return
	}
	if req.CurrentVersionType == "" {
		req.CurrentVersionType = "manual"
	}
	if req.CheckConfig == "" {
		req.CheckConfig = "{}"
	}

	id, err := dao.CreateSoftware(&req)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}

	software, _ := dao.GetSoftwareByID(id)
	writeJSON(w, http.StatusCreated, software)
}

func (c *SoftwareController) Update(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	body, err := io.ReadAll(r.Body)
	if err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	var rawFields map[string]interface{}
	if err := json.Unmarshal(body, &rawFields); err != nil {
		rawFields = nil
	}

	var req model.Software
	if err := json.Unmarshal(body, &req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	req.ID = id
	if strings.TrimSpace(req.Name) == "" {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "软件名称不能为空")
		return
	}
	if req.CheckType == "" {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "检测方式不能为空")
		return
	}

	// 保留未在请求中传递的字段
	existing, err := dao.GetSoftwareByID(id)
	if err != nil || existing == nil {
		writeError(w, http.StatusNotFound, "NOT_FOUND", "软件不存在")
		return
	}

	if _, ok := rawFields["current_version"]; !ok {
		req.CurrentVersion = existing.CurrentVersion
	}
	if _, ok := rawFields["enabled"]; !ok {
		req.Enabled = existing.Enabled
	}
	if _, ok := rawFields["current_version_config"]; !ok {
		req.CurrentVersionConfig = existing.CurrentVersionConfig
	}
	if _, ok := rawFields["website"]; !ok {
		req.Website = existing.Website
	}
	if _, ok := rawFields["current_version_type"]; !ok {
		req.CurrentVersionType = existing.CurrentVersionType
	}
	if _, ok := rawFields["check_config"]; !ok {
		req.CheckConfig = existing.CheckConfig
	}

	if err := dao.UpdateSoftware(&req); err != nil {
		if err.Error() == "软件不存在" {
			writeError(w, http.StatusNotFound, "NOT_FOUND", err.Error())
		} else {
			writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		}
		return
	}

	software, _ := dao.GetSoftwareByID(id)
	writeJSON(w, http.StatusOK, software)
}

func (c *SoftwareController) Delete(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	if err := dao.DeleteSoftware(id); err != nil {
		if err.Error() == "软件不存在" {
			writeError(w, http.StatusNotFound, "NOT_FOUND", err.Error())
		} else {
			writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		}
		return
	}

	writeJSON(w, http.StatusOK, map[string]string{"id": fmt.Sprintf("%d", id)})
}

type toggleEnabledRequest struct {
	Enabled bool `json:"enabled"`
}

func (c *SoftwareController) ToggleEnabled(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	var req toggleEnabledRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	if err := dao.UpdateSoftwareEnabled(id, req.Enabled); err != nil {
		if err.Error() == "软件不存在" {
			writeError(w, http.StatusNotFound, "NOT_FOUND", err.Error())
		} else {
			writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		}
		return
	}

	writeJSON(w, http.StatusOK, map[string]bool{"enabled": req.Enabled})
}

func (c *SoftwareController) ReportVersion(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	var req reportVersionRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	// Decode base64 raw_output if present (agent uses base64 to avoid JSON escaping issues)
	if req.RawOutputB64 != "" {
		if b, err := base64.StdEncoding.DecodeString(req.RawOutputB64); err == nil {
			req.RawOutput = string(b)
		}
	}

	software, err := dao.GetSoftwareByID(id)
	if err != nil || software == nil {
		writeError(w, http.StatusNotFound, "NOT_FOUND", "软件不存在")
		return
	}

	version := ""
	if req.Version != "" {
		version = model.CleanVersion(req.Version)
	} else if req.RawOutput != "" {
		version = model.CleanVersion(strings.TrimSpace(req.RawOutput))
		if software.CurrentVersionConfig != "" {
			var cfg service.ExtractConfig
			if err := json.Unmarshal([]byte(software.CurrentVersionConfig), &cfg); err == nil {
				if v, err := service.ExtractVersion(req.RawOutput, cfg); err == nil {
					version = model.CleanVersion(v)
				}
			}
		}
	} else {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "缺少 version 或 raw_output")
		return
	}

	if err := dao.UpdateSoftwareCurrentVersion(id, version); err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}

	lastVh, _ := dao.GetLatestVersionHistory(id)
	if lastVh == nil || lastVh.Version != version {
		dao.CreateVersionHistory(&model.VersionHistory{
			SoftwareID: id,
			Version:    version,
			Source:     "agent",
		})
	}

	// 仅当上报的版本与之前记录的 current_version 不同、且确实低于 latest_version 时才发通知
	// 避免每次 agent 定时上报相同版本时重复推送，也避免上报版本高于最新版本时误报
	if version != "" && version != software.CurrentVersion && model.CompareVersions(version, software.LatestVersion) == model.StatusOutdated {
		settings, _ := dao.GetSettings()
		if settings != nil && settings.NotifyChannel != "" {
			service.SendSoftwareUpdateNotification(software.Name, version, software.LatestVersion, settings.NotifyChannel, settings.NotifyConfig)
		}
	}

	writeJSON(w, http.StatusOK, map[string]string{"version": version})
}

func (c *SoftwareController) AgentShell(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	software, err := dao.GetSoftwareByID(id)
	if err != nil || software == nil {
		writeError(w, http.StatusNotFound, "NOT_FOUND", "软件不存在")
		return
	}

	settings, err := dao.GetSettings()
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}

	endpoint := settings.AgentEndpoint
	if endpoint == "" {
		endpoint = r.Header.Get("Origin")
	}

	script := fmt.Sprintf(model.AgentShellTemplate,
		fmt.Sprintf("%d", software.ID),
		software.Name,
		c.AdminToken,
		endpoint,
	)

	checksum := fmt.Sprintf("%x", sha1.Sum([]byte(script)))
	w.Header().Set("X-Checksum-Sha1", checksum)
	w.Header().Set("Content-Type", "text/plain; charset=utf-8")
	w.WriteHeader(http.StatusOK)
	w.Write([]byte(script))
}

func (c *SoftwareController) AgentScript(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	software, err := dao.GetSoftwareByID(id)
	if err != nil || software == nil {
		writeError(w, http.StatusNotFound, "NOT_FOUND", "软件不存在")
		return
	}

	if software.CurrentVersionConfig == "" {
		writeError(w, http.StatusBadRequest, "NOT_AGENT", "该软件未配置为自动上报模式")
		return
	}

	var cfg agentFullConfig
	if err := json.Unmarshal([]byte(software.CurrentVersionConfig), &cfg); err != nil {
		writeError(w, http.StatusInternalServerError, "INVALID_CONFIG", "配置格式错误")
		return
	}

	settings, _ := dao.GetSettings()
	freq := "daily"
	if settings != nil && settings.AgentReportFrequency != "" {
		freq = settings.AgentReportFrequency
	}

	writeJSON(w, http.StatusOK, map[string]string{
		"command":          cfg.Command,
		"output_source":    cfg.OutputSource,
		"report_frequency": freq,
	})
}

func (c *SoftwareController) ExtractTest(w http.ResponseWriter, r *http.Request) {
	var req extractTestRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	result, err := service.ExtractVersion(req.RawOutput, service.ExtractConfig{
		Mode:  req.ExtractMode,
		Regex: req.ExtractRegex,
		Pipe:  req.ExtractPipe,
	})
	if err != nil {
		writeJSON(w, http.StatusOK, map[string]string{"error": err.Error()})
		return
	}

	writeJSON(w, http.StatusOK, map[string]string{"result": result})
}

func (c *SoftwareController) AgentScriptTest(w http.ResponseWriter, r *http.Request) {
	var req extractTestRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	result, err := service.ExtractVersion(req.RawOutput, service.ExtractConfig{
		Mode:  req.ExtractMode,
		Regex: req.ExtractRegex,
		Pipe:  req.ExtractPipe,
	})
	if err != nil {
		writeJSON(w, http.StatusOK, map[string]string{"error": err.Error()})
		return
	}

	writeJSON(w, http.StatusOK, map[string]string{"result": result})
}

func requestScheme(r *http.Request) string {
	if proto := r.Header.Get("X-Forwarded-Proto"); proto != "" {
		return proto
	}
	if r.TLS != nil {
		return "https"
	}
	return "http"
}

func (c *SoftwareController) InstallScript(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	software, err := dao.GetSoftwareByID(id)
	if err != nil || software == nil {
		writeError(w, http.StatusNotFound, "NOT_FOUND", "软件不存在")
		return
	}

	settings, err := dao.GetSettings()
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}

	endpoint := settings.AgentEndpoint
	if endpoint == "" {
		endpoint = fmt.Sprintf("%s://%s", requestScheme(r), r.Host)
	}

	freq := "daily"
	if settings.AgentReportFrequency != "" {
		freq = settings.AgentReportFrequency
	}

	script := fmt.Sprintf(model.InstallShellTemplate,
		c.AdminToken, endpoint, fmt.Sprintf("%d", id), software.Name, freq,
	)

	w.Header().Set("Content-Type", "text/plain; charset=utf-8")
	w.WriteHeader(http.StatusOK)
	_, _ = w.Write([]byte(script))
}
