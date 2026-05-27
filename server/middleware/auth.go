package middleware

import (
	"encoding/json"
	"net/http"
	"strings"

	"github.com/fengqi/dretion/service"
)

func Auth(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		header := r.Header.Get("Authorization")
		if header == "" || !strings.HasPrefix(header, "Bearer ") {
			writeAuthError(w, "缺少认证令牌")
			return
		}

		token := strings.TrimPrefix(header, "Bearer ")
		if !service.ValidateToken(token) {
			writeAuthError(w, "无效的认证令牌")
			return
		}

		next.ServeHTTP(w, r)
	})
}

func writeAuthError(w http.ResponseWriter, message string) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(http.StatusUnauthorized)
	json.NewEncoder(w).Encode(map[string]interface{}{
		"ok":    false,
		"error": map[string]string{"code": "UNAUTHORIZED", "message": message},
	})
}
