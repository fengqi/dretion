package controller

import (
	"context"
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

	result := c.CheckSvc.CheckSingle(context.Background(), software)
	writeJSON(w, http.StatusOK, result)
}

func (c *CheckController) CheckAll(w http.ResponseWriter, r *http.Request) {
	results := c.CheckSvc.CheckAll(context.Background())
	writeJSON(w, http.StatusOK, results)
}
