package main

import (
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/fengqi/dretion/config"
	"github.com/fengqi/dretion/dao"
	"github.com/fengqi/dretion/router"
	"github.com/fengqi/dretion/service"
)

func init() {
	loc, err := time.LoadLocation("Asia/Shanghai")
	if err == nil {
		time.Local = loc
	}
	_ = os.Setenv("TZ", "Asia/Shanghai")
}

func main() {
	cfg := config.Load()

	service.SetStaticToken(cfg.AdminToken)

	dao.InitDB(cfg.DataDir, cfg.DatabaseURL)

	checkSvc := service.NewCheckService()
	scheduler := service.NewScheduler(checkSvc)
	scheduler.Start()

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
