package service

import (
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"fmt"
	"sync"
)

var (
	validTokens = make(map[string]bool)
	tokenMu     sync.RWMutex
	staticToken string
)

func SetStaticToken(token string) {
	staticToken = token
}

func ValidateToken(token string) bool {
	if token == "" {
		return false
	}

	if staticToken != "" && token == staticToken {
		return true
	}

	tokenMu.RLock()
	defer tokenMu.RUnlock()
	return validTokens[token]
}

func VerifyPassword(adminPassword, inputPassword string) bool {
	return adminPassword != "" && inputPassword == adminPassword
}

func GenerateToken() (string, error) {
	randomBytes := make([]byte, 32)
	if _, err := rand.Read(randomBytes); err != nil {
		return "", fmt.Errorf("生成随机数失败: %w", err)
	}

	hash := sha256.Sum256(randomBytes)
	token := base64.RawURLEncoding.EncodeToString(hash[:])

	tokenMu.Lock()
	validTokens[token] = true
	tokenMu.Unlock()

	return token, nil
}
