package config

import "os"

type Config struct {
	Port          string
	AdminPassword string
	AdminToken    string
	DataDir       string
	DatabaseURL   string
}

func Load() *Config {
	return &Config{
		Port:          getEnv("DRETION_PORT", "8080"),
		AdminPassword: os.Getenv("DRETION_ADMIN_PASSWORD"),
		AdminToken:    os.Getenv("DRETION_ADMIN_TOKEN"),
		DataDir:       getEnv("DRETION_DATA_DIR", "."),
		DatabaseURL:   getEnv("DRETION_DATABASE_URL", "sqlite:dretion.db"),
	}
}

func getEnv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}
