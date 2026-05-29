package controller

import (
	"context"
	"encoding/json"
	"net/http"
	"strconv"

	"github.com/fengqi/dretion/dao"
	"github.com/fengqi/dretion/service"
	"github.com/go-chi/chi/v5"
)

type CheckController struct {
	CheckSvc *service.CheckService
}

func (c *CheckController) CheckSingle(w http.ResponseWriter, r *http.Request) {
	idStr := chi.URLParam(r, "id")
	id, err := strconv.ParseInt(idStr, 10, 64)
	if err != nil {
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

	var cfg struct {
		URL    string            `json:"url"`
		Method string            `json:"method"`
		Body   string            `json:"body"`
		Auth   *service.AuthConfig `json:"auth"`
	}
	if err := json.Unmarshal(req.CheckConfig, &cfg); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "check_config 格式无效")
		return
	}

	method := cfg.Method
	if method == "" {
		method = "GET"
	}

	ctx := service.ContextWithBrowserHeaders(context.Background(), r.Header)
	respBody, err := service.FetchHTTP(ctx, cfg.URL, method, cfg.Body, cfg.Auth, nil)

	raw := ""
	if respBody != nil {
		raw = string(respBody)
	}

	resp := map[string]string{"raw_output": raw}
	if err != nil {
		resp["error"] = err.Error()
		writeJSON(w, http.StatusOK, resp)
		return
	}

	if req.ExtractMode != "" {
		var extractCfg struct {
			ExtractRegex string `json:"extract_regex"`
			ExtractPipe  string `json:"extract_pipe"`
		}
		json.Unmarshal(req.CheckConfig, &extractCfg)
		if v, err := service.ExtractVersion(raw, service.ExtractConfig{
			Mode:  req.ExtractMode,
			Regex: extractCfg.ExtractRegex,
			Pipe:  extractCfg.ExtractPipe,
		}); err == nil {
			resp["result"] = v
		} else {
			resp["result"] = raw
			resp["error"] = err.Error()
		}
	} else {
		resp["result"] = raw
	}

	writeJSON(w, http.StatusOK, resp)
}
