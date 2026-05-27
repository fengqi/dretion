package controller

import (
	"encoding/json"
	"net/http"

	"github.com/fengqi/dretion/service"
)

type AuthController struct {
	AdminPassword string
}

func (c *AuthController) Login(w http.ResponseWriter, r *http.Request) {
	var req struct {
		Password string `json:"password"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	if !service.VerifyPassword(c.AdminPassword, req.Password) {
		writeError(w, http.StatusUnauthorized, "UNAUTHORIZED", "密码错误")
		return
	}

	token, err := service.GenerateToken()
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", "生成令牌失败")
		return
	}

	writeJSON(w, http.StatusOK, map[string]interface{}{
		"token": token,
	})
}
