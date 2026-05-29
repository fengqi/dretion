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
		db, err = sql.Open("sqlite", dbPath+"?_pragma=journal_mode(WAL)&_pragma=busy_timeout(5000)")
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
			website TEXT,
			check_type TEXT NOT NULL,
			check_config TEXT NOT NULL DEFAULT '{}',
			current_version TEXT,
			current_version_type TEXT NOT NULL DEFAULT 'manual',
			current_version_config TEXT,
			latest_version TEXT,
			last_checked_at TEXT,
			latest_found_at TEXT,
			notify_channels TEXT NOT NULL DEFAULT '[]',
			enabled INTEGER NOT NULL DEFAULT 1,
			created_at TEXT NOT NULL DEFAULT (datetime('now')),
			updated_at TEXT NOT NULL DEFAULT (datetime('now'))
		)`,
		`CREATE TABLE IF NOT EXISTS version_history (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			software_id INTEGER NOT NULL,
			version TEXT NOT NULL,
			detected_at TEXT NOT NULL DEFAULT (datetime('now')),
			source TEXT NOT NULL DEFAULT '',
			FOREIGN KEY (software_id) REFERENCES software_entries(id) ON DELETE CASCADE
		)`,
		`CREATE TABLE IF NOT EXISTS settings (
			id INTEGER PRIMARY KEY CHECK (id = 1),
			github_token TEXT,
			check_interval_minutes INTEGER NOT NULL DEFAULT 360,
			check_cache_minutes INTEGER NOT NULL DEFAULT 10,
			notify_config TEXT NOT NULL DEFAULT '{}'
		)`,
		`INSERT OR IGNORE INTO settings (id) VALUES (1)`,
	}
	for _, q := range queries {
		if _, err := db.Exec(q); err != nil {
			log.Fatalf("数据库迁移失败: %v\nSQL: %s", err, q)
		}
	}

	// 兼容旧数据库：忽略列已存在的错误
	db.Exec(`ALTER TABLE settings ADD COLUMN check_cache_minutes INTEGER NOT NULL DEFAULT 10`)
	db.Exec(`ALTER TABLE settings ADD COLUMN agent_endpoint TEXT NOT NULL DEFAULT ''`)
}
