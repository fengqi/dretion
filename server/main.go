package main

import (
	"context"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"

	"github.com/fengqi/dretion/config"
	"github.com/fengqi/dretion/dao"
	"github.com/fengqi/dretion/router"
	"github.com/fengqi/dretion/service"
)

func main() {
	cfg := config.Load()

	service.SetStaticToken(cfg.AdminToken)

	dao.InitDB(cfg.DataDir, cfg.DatabaseURL)

	checkSvc := service.NewCheckService()
	scheduler := service.NewScheduler(checkSvc)
	scheduler.Start()

	// 启动时立即执行一次检测
	go func() {
		checkSvc.CheckAll(context.Background())
	}()

	r := router.New(cfg, webHandler())

	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)

	go func() {
		<-quit
		log.Println("正在关闭服务...")
		scheduler.Stop()
		os.Exit(0)
	}()

	log.Printf("服务已启动，监听端口 :%s", cfg.Port)
	log.Fatal(http.ListenAndServe(":"+cfg.Port, r))
}
