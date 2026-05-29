package config

import (
	"log"
	"os"
)

type Config struct {
	Port        string
	AdminToken  string
	DataDir     string
	DatabaseURL string
}

func Load() *Config {
	adminToken := os.Getenv("DRETION_ADMIN_TOKEN")
	if adminToken == "" {
		log.Fatal("DRETION_ADMIN_TOKEN 未设置")
	}

	return &Config{
		Port:        getEnv("DRETION_PORT", "8080"),
		AdminToken:  adminToken,
		DataDir:     getEnv("DRETION_DATA_DIR", "."),
		DatabaseURL: getEnv("DRETION_DATABASE_URL", "sqlite:dretion.db"),
	}
}

func getEnv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}
