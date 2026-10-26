package model

type Software struct {
	ID                   int64  `json:"id"`
	Name                 string `json:"name"`
	Website              string `json:"website"`
	CheckType            string `json:"check_type"`
	CheckConfig          string `json:"check_config"`
	CurrentVersion       string `json:"current_version"`
	CurrentVersionType   string `json:"current_version_type"`
	CurrentVersionConfig string `json:"current_version_config"`
	LatestVersion        string `json:"latest_version"`
	LastCheckedAt        string `json:"last_checked_at"`
	LatestFoundAt        string `json:"latest_found_at"`
	Enabled              bool   `json:"enabled"`
	CreatedAt            string `json:"created_at"`
	UpdatedAt            string `json:"updated_at"`

	// Status 派生字段不入库：unknown / current / outdated
	Status string `json:"status"`
}

type VersionHistory struct {
	ID         int64  `json:"id"`
	SoftwareID int64  `json:"software_id"`
	Version    string `json:"version"`
	DetectedAt string `json:"detected_at"`
	Source     string `json:"source,omitempty"`
}

type PaginatedSoftware struct {
	Items    []Software `json:"items"`
	Total    int        `json:"total"`
	Page     int        `json:"page"`
	PageSize int        `json:"page_size"`
}
