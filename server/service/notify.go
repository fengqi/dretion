package service

import (
	"bytes"
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"strings"
)

// NotifyChannelConfig 是从设置中解析出的各渠道通知配置。
type NotifyChannelConfig struct {
	Ntfy        *NtfyConfig        `json:"ntfy,omitempty"`
	Gotify      *GotifyConfig      `json:"gotify,omitempty"`
	Bark        *BarkConfig        `json:"bark,omitempty"`
	ServerChan3 *ServerChan3Config `json:"serverchan3,omitempty"`
}

// NtfyConfig 对应 ntfy 推送配置，POST {server}/{topic}。
type NtfyConfig struct {
	Server string `json:"server"`
	Topic  string `json:"topic"`
}

// GotifyConfig 对应 Gotify 推送配置，POST {server}/message?token={token}。
type GotifyConfig struct {
	Server string `json:"server"`
	Token  string `json:"token"`
}

// BarkConfig 对应 Bark 批量推送配置，POST {server}/push。
type BarkConfig struct {
	Server     string   `json:"server"`
	DeviceKeys []string `json:"device_keys"`
}

// ServerChan3Config 对应 Server酱³ 推送配置，POST https://{uid}.push.ft07.com/send/{sendkey}.send。
type ServerChan3Config struct {
	UID     string `json:"uid"`
	SendKey string `json:"sendkey"`
}

func sendNtfy(cfg *NtfyConfig, title, message string) error {
	body, _ := json.Marshal(map[string]string{
		"topic":   cfg.Topic,
		"title":   title,
		"message": message,
	})
	resp, err := http.Post(cfg.Server, "application/json", bytes.NewReader(body))
	if err != nil {
		return fmt.Errorf("ntfy 请求失败: %w", err)
	}
	defer resp.Body.Close()
	if resp.StatusCode >= 400 {
		return fmt.Errorf("ntfy HTTP %d", resp.StatusCode)
	}
	return nil
}

func sendGotify(cfg *GotifyConfig, title, message string) error {
	url := strings.TrimRight(cfg.Server, "/") + "/message?token=" + cfg.Token
	body, _ := json.Marshal(map[string]string{
		"title":   title,
		"message": message,
	})
	resp, err := http.Post(url, "application/json", bytes.NewReader(body))
	if err != nil {
		return fmt.Errorf("gotify 请求失败: %w", err)
	}
	defer resp.Body.Close()
	if resp.StatusCode >= 400 {
		return fmt.Errorf("gotify HTTP %d", resp.StatusCode)
	}
	return nil
}

func sendBark(cfg *BarkConfig, title, message string) error {
	server := cfg.Server
	if server == "" {
		server = "https://api.day.app"
	}
	url := strings.TrimRight(server, "/") + "/push"
	payload := map[string]interface{}{
		"device_keys": cfg.DeviceKeys,
		"title":       title,
		"body":        message,
		"group":       "dretion",
	}
	body, _ := json.Marshal(payload)
	resp, err := http.Post(url, "application/json", bytes.NewReader(body))
	if err != nil {
		return fmt.Errorf("bark 请求失败: %w", err)
	}
	defer resp.Body.Close()
	if resp.StatusCode >= 400 {
		return fmt.Errorf("bark HTTP %d", resp.StatusCode)
	}
	return nil
}

func sendServerChan3(cfg *ServerChan3Config, title, message string) error {
	url := fmt.Sprintf("https://%s.push.ft07.com/send/%s.send", cfg.UID, cfg.SendKey)
	payload := map[string]string{
		"title": title,
		"desp":  message,
		"tags":  "dretion",
	}
	body, _ := json.Marshal(payload)
	resp, err := http.Post(url, "application/json", bytes.NewReader(body))
	if err != nil {
		return fmt.Errorf("serverchan3 请求失败: %w", err)
	}
	defer resp.Body.Close()
	if resp.StatusCode >= 400 {
		return fmt.Errorf("serverchan3 HTTP %d", resp.StatusCode)
	}
	return nil
}

// SendSoftwareUpdateNotification 向全局配置的通知渠道推送版本更新通知。
// notifyChannel 是 settings.notify_channel 指定的单渠道名称。
// notifyConfigStr 是 settings.notify_config 的 JSON 字符串。
func SendSoftwareUpdateNotification(softwareName, currentVersion, latestVersion string, notifyChannel string, notifyConfigStr string) {
	if notifyChannel == "" {
		return
	}

	var cfg NotifyChannelConfig
	if err := json.Unmarshal([]byte(notifyConfigStr), &cfg); err != nil {
		log.Printf("[通知] 解析通知配置失败: %v", err)
		return
	}

	title := fmt.Sprintf("📦 %s 有新版本", softwareName)
	message := fmt.Sprintf("当前版本: %s\n最新版本: %s", currentVersion, latestVersion)

	switch notifyChannel {
	case "ntfy":
		if cfg.Ntfy == nil || cfg.Ntfy.Server == "" || cfg.Ntfy.Topic == "" {
			return
		}
		if err := sendNtfy(cfg.Ntfy, title, message); err != nil {
			log.Printf("[通知] ntfy 发送失败: %v", err)
		} else {
			log.Printf("[通知] ntfy 发送成功: %s", softwareName)
		}
	case "gotify":
		if cfg.Gotify == nil || cfg.Gotify.Server == "" || cfg.Gotify.Token == "" {
			return
		}
		if err := sendGotify(cfg.Gotify, title, message); err != nil {
			log.Printf("[通知] gotify 发送失败: %v", err)
		} else {
			log.Printf("[通知] gotify 发送成功: %s", softwareName)
		}
	case "bark":
		if cfg.Bark == nil || len(cfg.Bark.DeviceKeys) == 0 {
			return
		}
		if err := sendBark(cfg.Bark, title, message); err != nil {
			log.Printf("[通知] bark 发送失败: %v", err)
		} else {
			log.Printf("[通知] bark 发送成功: %s", softwareName)
		}
	case "serverchan3":
		if cfg.ServerChan3 == nil || cfg.ServerChan3.SendKey == "" {
			return
		}
		if err := sendServerChan3(cfg.ServerChan3, title, message); err != nil {
			log.Printf("[通知] serverchan3 发送失败: %v", err)
		} else {
			log.Printf("[通知] serverchan3 发送成功: %s", softwareName)
		}
	}
}
