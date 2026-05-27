package controller

import (
	"encoding/json"
	"fmt"
	"net/http"
	"strconv"
	"strings"

	"github.com/fengqi/dretion/dao"
	"github.com/fengqi/dretion/model"
	"github.com/go-chi/chi/v5"
)

type SoftwareController struct{}

func (c *SoftwareController) List(w http.ResponseWriter, r *http.Request) {
	filter := r.URL.Query().Get("filter")

	list, err := dao.ListSoftware(filter)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}
	if list == nil {
		list = []model.Software{}
	}

	writeJSON(w, http.StatusOK, list)
}

func (c *SoftwareController) Get(w http.ResponseWriter, r *http.Request) {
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

	writeJSON(w, http.StatusOK, software)
}

func (c *SoftwareController) VersionHistory(w http.ResponseWriter, r *http.Request) {
	idStr := chi.URLParam(r, "id")
	id, err := strconv.ParseInt(idStr, 10, 64)
	if err != nil {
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
	if req.NotifyChannels == "" {
		req.NotifyChannels = "[]"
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
	idStr := chi.URLParam(r, "id")
	id, err := strconv.ParseInt(idStr, 10, 64)
	if err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	var req model.Software
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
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

	if req.NotifyChannels == "" {
		req.NotifyChannels = existing.NotifyChannels
	}
	if req.CurrentVersionType == "" {
		req.CurrentVersionType = existing.CurrentVersionType
	}
	if req.CheckConfig == "" {
		req.CheckConfig = existing.CheckConfig
	}
	if req.CurrentVersion == nil {
		req.CurrentVersion = existing.CurrentVersion
	}
	if req.CurrentVersionConfig == nil && existing.CurrentVersionConfig != nil {
		req.CurrentVersionConfig = existing.CurrentVersionConfig
	}
	if req.CurrentVersionConfig != nil && *req.CurrentVersionConfig == "" {
		req.CurrentVersionConfig = nil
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
	idStr := chi.URLParam(r, "id")
	id, err := strconv.ParseInt(idStr, 10, 64)
	if err != nil {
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
