package router

import (
	"net/http"
	"path/filepath"

	"github.com/fengqi/dretion/config"
	"github.com/fengqi/dretion/controller"
	"github.com/fengqi/dretion/middleware"
	"github.com/fengqi/dretion/service"
	"github.com/go-chi/chi/v5"
)

func New(cfg *config.Config) http.Handler {
	r := chi.NewRouter()

	r.Use(middleware.CORS)

	checkSvc := service.NewCheckService()

	authCtrl := &controller.AuthController{AdminPassword: cfg.AdminPassword}
	softwareCtrl := &controller.SoftwareController{}
	checkCtrl := &controller.CheckController{CheckSvc: checkSvc}
	settingsCtrl := &controller.SettingsController{}

	publicDir := filepath.Join(cfg.DataDir, "public")

	// 无需认证的路由
	r.Group(func(r chi.Router) {
		r.Post("/api/login", authCtrl.Login)
	})

	// 需要认证的路由
	r.Group(func(r chi.Router) {
		r.Use(middleware.Auth)

		r.Get("/api/software", softwareCtrl.List)
		r.Get("/api/software/{id}", softwareCtrl.Get)
		r.Get("/api/software/{id}/history", softwareCtrl.VersionHistory)
		r.Post("/api/software", softwareCtrl.Create)
		r.Put("/api/software/{id}", softwareCtrl.Update)
		r.Delete("/api/software/{id}", softwareCtrl.Delete)

		r.Post("/api/check/{id}", checkCtrl.CheckSingle)
		r.Post("/api/check-all", checkCtrl.CheckAll)

		r.Get("/api/settings", settingsCtrl.Get)
		r.Put("/api/settings", settingsCtrl.Update)
	})

	// 静态文件
	fileServer := http.FileServer(http.Dir(publicDir))
	r.Handle("/*", fileServer)

	return r
}
