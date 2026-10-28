package model

type Settings struct {
	GitHubToken          string `json:"github_token"`
	CheckIntervalMinutes int    `json:"check_interval_minutes"`
	CheckCacheMinutes    int    `json:"check_cache_minutes"`
	PageSize             int    `json:"page_size"`
	HTTPTimeoutSeconds   int    `json:"http_timeout_seconds"`
	HTTPRetryCount       int    `json:"http_retry_count"`
	NotifyConfig         string `json:"notify_config"`
	NotifyChannel        string `json:"notify_channel"`
	AgentEndpoint        string `json:"agent_endpoint"`
	AgentReportFrequency string `json:"agent_report_frequency"`
}

type NtfyConfig struct {
	Server string `json:"server"`
	Topic  string `json:"topic"`
}

type GotifyConfig struct {
	Server string `json:"server"`
	Token  string `json:"token"`
}

type BarkConfig struct {
	Server     string   `json:"server"`
	DeviceKeys []string `json:"device_keys"`
}

type ServerChan3Config struct {
	UID     string `json:"uid"`
	SendKey string `json:"sendkey"`
}

type NotifyChannelConfig struct {
	Ntfy        *NtfyConfig        `json:"ntfy,omitempty"`
	Gotify      *GotifyConfig      `json:"gotify,omitempty"`
	Bark        *BarkConfig        `json:"bark,omitempty"`
	ServerChan3 *ServerChan3Config `json:"serverchan3,omitempty"`
}
