package controller

import (
	"net/http"
)

type AuthController struct {
	AdminToken string
}

func (c *AuthController) Login(w http.ResponseWriter, r *http.Request) {
	if c.AdminToken == "" {
		writeError(w, http.StatusInternalServerError, "CONFIG_ERROR", "服务端未配置 admin_token")
		return
	}

	writeJSON(w, http.StatusOK, map[string]interface{}{
		"token": c.AdminToken,
	})
}
