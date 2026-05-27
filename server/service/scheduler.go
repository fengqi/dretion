package service

import (
	"context"
	"log"
	"sync"
	"time"

	"github.com/fengqi/dretion/dao"
	"github.com/robfig/cron/v3"
)

type Scheduler struct {
	cron     *cron.Cron
	checkSvc *CheckService
	lastRun  time.Time
	mu       sync.Mutex
}

func NewScheduler(checkSvc *CheckService) *Scheduler {
	return &Scheduler{
		cron:     cron.New(),
		checkSvc: checkSvc,
	}
}

func (s *Scheduler) Start() {
	s.cron.AddFunc("@every 1m", func() {
		settings, err := dao.GetSettings()
		if err != nil {
			log.Printf("读取设置失败: %v", err)
			return
		}

		s.mu.Lock()
		last := s.lastRun
		s.mu.Unlock()

		interval := time.Duration(settings.CheckIntervalMinutes) * time.Minute
		if time.Since(last) < interval {
			return
		}

		s.mu.Lock()
		s.lastRun = time.Now()
		s.mu.Unlock()

		ctx := context.Background()
		if err := s.checkSvc.CheckAll(ctx); err != nil {
			log.Printf("定时检测失败: %v", err)
		} else {
			log.Println("定时全量检测完成")
		}
	})
	s.cron.Start()
	log.Println("定时调度器已启动")
}

func (s *Scheduler) Stop() {
	s.cron.Stop()
}
