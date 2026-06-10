package dao

import (
	"database/sql"
	"log"
	"os"
	"path/filepath"
	"strings"
	"sync"

	_ "modernc.org/sqlite"
)

var (
	db   *sql.DB
	once sync.Once
)

func InitDB(dataDir, databaseURL string) *sql.DB {
	once.Do(func() {
		dbPath := databaseURL
		if strings.HasPrefix(dbPath, "sqlite:") {
			dbPath = dbPath[7:]
		}
		if !filepath.IsAbs(dbPath) {
			dbPath = filepath.Join(dataDir, dbPath)
		}

		dir := filepath.Dir(dbPath)
		if err := os.MkdirAll(dir, 0755); err != nil {
			log.Fatalf("创建数据库目录失败: %v", err)
		}

		var err error
		db, err = sql.Open("sqlite", dbPath+"?_pragma=journal_mode(WAL)&_pragma=busy_timeout(5000)&_timezone=Asia/Shanghai")
		if err != nil {
			log.Fatalf("打开数据库失败: %v", err)
		}

		if err = db.Ping(); err != nil {
			log.Fatalf("数据库连接失败: %v", err)
		}

		migrate()
		log.Println("数据库初始化完成")
	})
	return db
}

func GetDB() *sql.DB {
	return db
}

func migrate() {
	queries := []string{
		`CREATE TABLE IF NOT EXISTS software_entries (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			name TEXT NOT NULL,
			website TEXT NOT NULL DEFAULT '',
			check_type TEXT NOT NULL DEFAULT '',
			check_config TEXT NOT NULL DEFAULT '{}',
			current_version TEXT NOT NULL DEFAULT '',
			current_version_type TEXT NOT NULL DEFAULT 'manual',
			current_version_config TEXT NOT NULL DEFAULT '',
			latest_version TEXT NOT NULL DEFAULT '',
			last_checked_at TEXT NOT NULL DEFAULT '',
			latest_found_at TEXT NOT NULL DEFAULT '',
			enabled INTEGER NOT NULL DEFAULT 1,
			created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
			updated_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
		)`,
		`CREATE TABLE IF NOT EXISTS version_history (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			software_id INTEGER NOT NULL,
			version TEXT NOT NULL,
			detected_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
			source TEXT NOT NULL DEFAULT '',
			FOREIGN KEY (software_id) REFERENCES software_entries(id) ON DELETE CASCADE
		)`,
		`CREATE TABLE IF NOT EXISTS settings (
			key TEXT PRIMARY KEY,
			value TEXT NOT NULL DEFAULT ''
		)`,
		`INSERT OR IGNORE INTO settings (key, value) VALUES ('github_token', '')`,
		`INSERT OR IGNORE INTO settings (key, value) VALUES ('check_interval_minutes', '1440')`,
		`INSERT OR IGNORE INTO settings (key, value) VALUES ('check_cache_minutes', '10')`,
		`INSERT OR IGNORE INTO settings (key, value) VALUES ('notify_config', '{}')`,
		`INSERT OR IGNORE INTO settings (key, value) VALUES ('agent_endpoint', '')`,
		`INSERT OR IGNORE INTO settings (key, value) VALUES ('agent_report_frequency', 'weekly')`,
		`INSERT OR IGNORE INTO settings (key, value) VALUES ('page_size', '10')`,

		// 清理已有数据中的 v/V 前缀（check_flow.go 已保证新数据无此前缀）
		`UPDATE software_entries SET latest_version = SUBSTR(latest_version, 2) WHERE latest_version GLOB '[vV]*'`,
		`UPDATE software_entries SET current_version = SUBSTR(current_version, 2) WHERE current_version GLOB '[vV]*'`,

		// 修复旧数据中可能存在的 NULL 列
		`UPDATE software_entries SET current_version = '' WHERE current_version IS NULL`,
		`UPDATE software_entries SET latest_version = '' WHERE latest_version IS NULL`,
		`UPDATE software_entries SET last_checked_at = '' WHERE last_checked_at IS NULL`,
		`UPDATE software_entries SET latest_found_at = '' WHERE latest_found_at IS NULL`,
		`UPDATE software_entries SET website = '' WHERE website IS NULL`,
		`UPDATE software_entries SET check_config = '{}' WHERE check_config IS NULL`,
	}
	for _, q := range queries {
		if _, err := db.Exec(q); err != nil {
			log.Fatalf("数据库迁移失败: %v\nSQL: %s", err, q)
		}
	}
}
