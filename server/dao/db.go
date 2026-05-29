package dao

import (
	"database/sql"
	"fmt"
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
	}
	for _, q := range queries {
		if _, err := db.Exec(q); err != nil {
			log.Fatalf("数据库迁移失败: %v\nSQL: %s", err, q)
		}
	}

	migrateSettings()
}

func migrateSettings() {
	// 检测旧表格式（含 id 列）
	var hasOldCol int
	err := db.QueryRow("SELECT COUNT(*) FROM pragma_table_info('settings') WHERE name = 'id'").Scan(&hasOldCol)
	if err == nil && hasOldCol > 0 {
		log.Println("检测到旧版 settings 表，迁移到 key-value 格式...")

		var token *string
		var interval, cache int
		var notify, endpoint string
		err := db.QueryRow(
			`SELECT github_token, check_interval_minutes, check_cache_minutes, notify_config, agent_endpoint FROM settings WHERE id = 1`,
		).Scan(&token, &interval, &cache, &notify, &endpoint)
		if err == nil {
			// 暂存旧数据
			oldToken := coalesce(token, "")
			oldInterval := fmt.Sprintf("%d", interval)
			oldCache := fmt.Sprintf("%d", cache)
			oldNotify := notify
			oldEndpoint := endpoint

			db.Exec("DROP TABLE settings")
			db.Exec(`CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT NOT NULL DEFAULT '')`)

			upsert := func(key, val string) {
				db.Exec("INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)", key, val)
			}
			upsert("github_token", oldToken)
			upsert("check_interval_minutes", oldInterval)
			upsert("check_cache_minutes", oldCache)
			upsert("notify_config", oldNotify)
			upsert("agent_endpoint", oldEndpoint)
		} else {
			db.Exec("DROP TABLE settings")
			createSettingsTable()
			ensureSettingsDefaults()
		}
		log.Println("settings 表迁移完成")
		return
	}

	// 创建或确保 key-value 表存在
	createSettingsTable()
	ensureSettingsDefaults()
}

func createSettingsTable() {
	db.Exec(`CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT NOT NULL DEFAULT '')`)
}

func ensureSettingsDefaults() {
	defaults := map[string]string{
		"github_token":           "",
		"check_interval_minutes": "360",
		"check_cache_minutes":    "10",
		"notify_config":          "{}",
		"agent_endpoint":         "",
	}
	for k, v := range defaults {
		db.Exec("INSERT OR IGNORE INTO settings (key, value) VALUES (?, ?)", k, v)
	}
}

func coalesce(s *string, def string) string {
	if s == nil {
		return def
	}
	return *s
}
