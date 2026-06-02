package controller

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"strings"

	"github.com/fengqi/dretion/dao"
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
	var respBody []byte
	var fetchErr error

	if req.CheckType == "github_release" {
		var ghCfg struct {
			Repo string `json:"repo"`
		}
		if err := json.Unmarshal(req.CheckConfig, &ghCfg); err != nil {
			fetchErr = fmt.Errorf("check_config 格式无效: %w", err)
		} else {
			parts := strings.SplitN(ghCfg.Repo, "/", 2)
			if len(parts) == 2 {
				url := fmt.Sprintf("https://api.github.com/repos/%s/releases/latest", ghCfg.Repo)
				respBody, fetchErr = service.FetchHTTP(ctx, url, "GET", "", nil, nil)
			} else {
				fetchErr = fmt.Errorf("仓库格式无效: %s", ghCfg.Repo)
			}
		}
	} else {
		var cfg struct {
			URL    string              `json:"url"`
			Method string              `json:"method"`
			Body   string              `json:"body"`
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
		respBody, fetchErr = service.FetchHTTP(ctx, cfg.URL, method, cfg.Body, cfg.Auth, nil)
	}

	raw := ""
	if respBody != nil {
		raw = string(respBody)
	}

	resp := map[string]string{"raw_output": raw}
	if fetchErr != nil {
		resp["error"] = fetchErr.Error()
		writeJSON(w, http.StatusOK, resp)
		return
	}

	if req.ExtractMode != "" {
		var extractCfg struct {
			ExtractRegex string `json:"extract_regex"`
			ExtractPipe  string `json:"extract_pipe"`
		}
		if err := json.Unmarshal(req.CheckConfig, &extractCfg); err == nil {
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
	} else {
		resp["result"] = raw
	}

	writeJSON(w, http.StatusOK, resp)
}
