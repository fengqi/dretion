package controller

import (
	"context"
	"encoding/json"
	"net/http"

	"github.com/fengqi/dretion/dao"
	"github.com/fengqi/dretion/model"
	"github.com/fengqi/dretion/service"
	"github.com/go-chi/chi/v5"
	"github.com/spf13/cast"
)

type CheckController struct {
	CheckSvc *service.CheckService
}

func (c *CheckController) CheckSingle(w http.ResponseWriter, r *http.Request) {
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

	ctx := service.ContextWithBrowserHeaders(context.Background(), r.Header)
	result := c.CheckSvc.CheckSingle(ctx, software)
	writeJSON(w, http.StatusOK, result)
}

func (c *CheckController) CheckAll(w http.ResponseWriter, r *http.Request) {
	ctx := service.ContextWithBrowserHeaders(context.Background(), r.Header)
	results := c.CheckSvc.CheckAll(ctx)
	writeJSON(w, http.StatusOK, results)
}

func (c *CheckController) CheckPreview(w http.ResponseWriter, r *http.Request) {
	var req struct {
		CheckType   string          `json:"check_type"`
		CheckConfig json.RawMessage `json:"check_config"`
		ExtractMode string          `json:"extract_mode"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	ctx := service.ContextWithBrowserHeaders(context.Background(), r.Header)

	var cfg model.CheckConfig
	if err := json.Unmarshal(req.CheckConfig, &cfg); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "check_config 格式无效")
		return
	}

	// 用请求中的 extract_mode 覆盖配置中的（前端分开传的）
	if req.ExtractMode != "" {
		cfg.ExtractMode = req.ExtractMode
	}

	var extracted, rawOutput string
	var checkerErr error

	switch req.CheckType {
	case "github_release":
		extracted, rawOutput, checkerErr = service.CheckGitHubRelease(ctx, &cfg)
	case "api":
		extracted, rawOutput, checkerErr = service.CheckAPI(ctx, &cfg)
	case "html_scrape":
		extracted, rawOutput, checkerErr = service.CheckHTMLScrape(ctx, &cfg)
	default:
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "不支持的检测类型")
		return
	}

	resp := map[string]string{"raw_output": rawOutput}
	if checkerErr != nil {
		resp["error"] = checkerErr.Error()
		writeJSON(w, http.StatusOK, resp)
		return
	}

	if v, err := service.ApplyExtractMode(extracted, cfg.ExtractMode, cfg.ExtractRegex, cfg.ExtractPipe); err != nil {
		resp["result"] = extracted
		resp["error"] = err.Error()
	} else {
		resp["result"] = v
	}

	writeJSON(w, http.StatusOK, resp)
}
