package model

type Software struct {
	ID                   int64   `json:"id"`
	Name                 string  `json:"name"`
	Website              *string `json:"website"`
	CheckType            string  `json:"check_type"`
	CheckConfig          string  `json:"check_config"`
	CurrentVersion       *string `json:"current_version"`
	CurrentVersionType   string  `json:"current_version_type"`
	CurrentVersionConfig *string `json:"current_version_config"`
	LatestVersion        *string `json:"latest_version"`
	LastCheckedAt        *string `json:"last_checked_at"`
	LatestFoundAt        *string `json:"latest_found_at"`
	NotifyChannels       string  `json:"notify_channels"`
	Enabled              bool    `json:"enabled"`
	CreatedAt            string  `json:"created_at"`
	UpdatedAt            string  `json:"updated_at"`
}

type VersionHistory struct {
	ID         int64  `json:"id"`
	SoftwareID int64  `json:"software_id"`
	Version    string `json:"version"`
	DetectedAt string `json:"detected_at"`
	Source     string `json:"source,omitempty"`
}

type Settings struct {
	GitHubToken          *string `json:"github_token"`
	CheckIntervalMinutes int     `json:"check_interval_minutes"`
	CheckCacheMinutes    int     `json:"check_cache_minutes"`
	PageSize             int     `json:"page_size"`
	NotifyConfig         string  `json:"notify_config"`
	AgentEndpoint        string  `json:"agent_endpoint"`
	AgentReportFrequency string  `json:"agent_report_frequency"`
}

type PaginatedSoftware struct {
	Items    []Software `json:"items"`
	Total    int        `json:"total"`
	Page     int        `json:"page"`
	PageSize int        `json:"page_size"`
}
