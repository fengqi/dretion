package router

import (
	"net/http"

	"github.com/fengqi/dretion/config"
	"github.com/fengqi/dretion/controller"
	"github.com/fengqi/dretion/middleware"
	"github.com/fengqi/dretion/service"
	"github.com/go-chi/chi/v5"
)

func New(cfg *config.Config, staticHandler http.Handler) http.Handler {
	r := chi.NewRouter()

	r.Use(middleware.CORS)

	checkSvc := service.NewCheckService()

	authCtrl := &controller.AuthController{AdminToken: cfg.AdminToken}
	softwareCtrl := &controller.SoftwareController{AdminToken: cfg.AdminToken}
	checkCtrl := &controller.CheckController{CheckSvc: checkSvc}
	settingsCtrl := &controller.SettingsController{}

	// 无需认证的路由
	r.Group(func(r chi.Router) {
		r.Post("/api/login", authCtrl.Login)
		r.Get("/api/software/{id}/install.sh", softwareCtrl.InstallScript)
	})

	// 需要认证的路由
	r.Group(func(r chi.Router) {
		r.Use(middleware.Auth)

		r.Get("/api/software", softwareCtrl.List)
		r.Get("/api/software/{id}", softwareCtrl.Get)
		r.Get("/api/software/{id}/history", softwareCtrl.VersionHistory)
		r.Post("/api/software", softwareCtrl.Create)
		r.Put("/api/software/{id}", softwareCtrl.Update)
		r.Put("/api/software/{id}/enabled", softwareCtrl.ToggleEnabled)
		r.Delete("/api/software/{id}", softwareCtrl.Delete)

		r.Post("/api/software/{id}/report", softwareCtrl.ReportVersion)
		r.Get("/api/software/{id}/agent.sh", softwareCtrl.AgentShell)
		r.Get("/api/software/{id}/agent-script", softwareCtrl.AgentScript)
		r.Post("/api/software/{id}/agent-script/test", softwareCtrl.AgentScriptTest)

		r.Post("/api/extract-test", softwareCtrl.ExtractTest)
		r.Post("/api/check-preview", checkCtrl.CheckPreview)
		r.Post("/api/check/{id}", checkCtrl.CheckSingle)
		r.Post("/api/check-all", checkCtrl.CheckAll)

		r.Get("/api/settings", settingsCtrl.Get)
		r.Put("/api/settings", settingsCtrl.Update)
	})

	// 静态文件（有前端构建产物时注册，否则为纯 API 模式）
	if staticHandler != nil {
		r.Handle("/*", staticHandler)
	}

	return r
}
