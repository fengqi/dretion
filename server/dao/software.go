package dao

import (
	"database/sql"
	"fmt"

	"github.com/fengqi/dretion/model"
)

func ListSoftware(filter string) ([]model.Software, error) {
	var query string
	switch filter {
	case "outdated":
		query = `SELECT id, name, website, check_type, check_config,
			current_version, current_version_type, current_version_config,
			latest_version, last_checked_at, latest_found_at,
			notify_channels, enabled, created_at, updated_at
			FROM software_entries
			WHERE latest_version IS NOT NULL AND current_version IS NOT NULL AND current_version != latest_version
			ORDER BY updated_at DESC`
	case "untracked":
		query = `SELECT id, name, website, check_type, check_config,
			current_version, current_version_type, current_version_config,
			latest_version, last_checked_at, latest_found_at,
			notify_channels, enabled, created_at, updated_at
			FROM software_entries
			WHERE current_version IS NULL
			ORDER BY updated_at DESC`
	default:
		query = `SELECT id, name, website, check_type, check_config,
			current_version, current_version_type, current_version_config,
			latest_version, last_checked_at, latest_found_at,
			notify_channels, enabled, created_at, updated_at
			FROM software_entries
			ORDER BY updated_at DESC`
	}

	rows, err := GetDB().Query(query)
	if err != nil {
		return nil, fmt.Errorf("查询软件列表失败: %w", err)
	}
	defer rows.Close()

	var list []model.Software
	for rows.Next() {
		var s model.Software
		var enabled int
		if err := rows.Scan(
			&s.ID, &s.Name, &s.Website, &s.CheckType, &s.CheckConfig,
			&s.CurrentVersion, &s.CurrentVersionType, &s.CurrentVersionConfig,
			&s.LatestVersion, &s.LastCheckedAt, &s.LatestFoundAt,
			&s.NotifyChannels, &enabled, &s.CreatedAt, &s.UpdatedAt,
		); err != nil {
			return nil, fmt.Errorf("扫描软件行失败: %w", err)
		}
		s.Enabled = enabled == 1
		list = append(list, s)
	}
	return list, rows.Err()
}

func GetSoftwareByID(id int64) (*model.Software, error) {
	query := `SELECT id, name, website, check_type, check_config,
		current_version, current_version_type, current_version_config,
		latest_version, last_checked_at, latest_found_at,
		notify_channels, enabled, created_at, updated_at
		FROM software_entries WHERE id = ?`

	var s model.Software
	var enabled int
	err := GetDB().QueryRow(query, id).Scan(
		&s.ID, &s.Name, &s.Website, &s.CheckType, &s.CheckConfig,
		&s.CurrentVersion, &s.CurrentVersionType, &s.CurrentVersionConfig,
		&s.LatestVersion, &s.LastCheckedAt, &s.LatestFoundAt,
		&s.NotifyChannels, &enabled, &s.CreatedAt, &s.UpdatedAt,
	)
	if err == sql.ErrNoRows {
		return nil, nil
	}
	if err != nil {
		return nil, fmt.Errorf("查询软件失败: %w", err)
	}
	s.Enabled = enabled == 1
	return &s, nil
}

func CreateSoftware(s *model.Software) (int64, error) {
	query := `INSERT INTO software_entries
		(name, website, check_type, check_config,
		 current_version, current_version_type, current_version_config,
		 notify_channels, enabled, created_at, updated_at)
		VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'), datetime('now'))`

	enabled := 0
	if s.Enabled {
		enabled = 1
	}

	result, err := GetDB().Exec(query,
		s.Name, s.Website, s.CheckType, s.CheckConfig,
		s.CurrentVersion, s.CurrentVersionType, s.CurrentVersionConfig,
		s.NotifyChannels, enabled,
	)
	if err != nil {
		return 0, fmt.Errorf("创建软件失败: %w", err)
	}
	return result.LastInsertId()
}

func UpdateSoftware(s *model.Software) error {
	query := `UPDATE software_entries SET
		name = ?, website = ?, check_type = ?, check_config = ?,
		current_version = ?, current_version_type = ?, current_version_config = ?,
		notify_channels = ?, enabled = ?, updated_at = datetime('now')
		WHERE id = ?`

	enabled := 0
	if s.Enabled {
		enabled = 1
	}

	result, err := GetDB().Exec(query,
		s.Name, s.Website, s.CheckType, s.CheckConfig,
		s.CurrentVersion, s.CurrentVersionType, s.CurrentVersionConfig,
		s.NotifyChannels, enabled, s.ID,
	)
	if err != nil {
		return fmt.Errorf("更新软件失败: %w", err)
	}
	rows, _ := result.RowsAffected()
	if rows == 0 {
		return fmt.Errorf("软件不存在")
	}
	return nil
}

func DeleteSoftware(id int64) error {
	result, err := GetDB().Exec("DELETE FROM software_entries WHERE id = ?", id)
	if err != nil {
		return fmt.Errorf("删除软件失败: %w", err)
	}
	rows, _ := result.RowsAffected()
	if rows == 0 {
		return fmt.Errorf("软件不存在")
	}
	return nil
}

func ListEnabledSoftware() ([]model.Software, error) {
	query := `SELECT id, name, website, check_type, check_config,
		current_version, current_version_type, current_version_config,
		latest_version, last_checked_at, latest_found_at,
		notify_channels, enabled, created_at, updated_at
		FROM software_entries WHERE enabled = 1
		ORDER BY updated_at DESC`

	rows, err := GetDB().Query(query)
	if err != nil {
		return nil, fmt.Errorf("查询启用的软件失败: %w", err)
	}
	defer rows.Close()

	var list []model.Software
	for rows.Next() {
		var s model.Software
		var enabled int
		if err := rows.Scan(
			&s.ID, &s.Name, &s.Website, &s.CheckType, &s.CheckConfig,
			&s.CurrentVersion, &s.CurrentVersionType, &s.CurrentVersionConfig,
			&s.LatestVersion, &s.LastCheckedAt, &s.LatestFoundAt,
			&s.NotifyChannels, &enabled, &s.CreatedAt, &s.UpdatedAt,
		); err != nil {
			return nil, fmt.Errorf("扫描软件行失败: %w", err)
		}
		s.Enabled = enabled == 1
		list = append(list, s)
	}
	return list, rows.Err()
}

func UpdateSoftwareLatestVersion(id int64, version string, foundAt string) error {
	_, err := GetDB().Exec(
		`UPDATE software_entries SET latest_version = ?, latest_found_at = ?, updated_at = datetime('now') WHERE id = ?`,
		version, foundAt, id,
	)
	return err
}

func UpdateSoftwareCheckedAt(id int64, checkedAt string) error {
	_, err := GetDB().Exec(
		`UPDATE software_entries SET last_checked_at = ?, updated_at = datetime('now') WHERE id = ?`,
		checkedAt, id,
	)
	return err
}

func UpdateSoftwareCurrentVersion(id int64, version string) error {
	_, err := GetDB().Exec(
		`UPDATE software_entries SET current_version = ?, updated_at = datetime('now') WHERE id = ?`,
		version, id,
	)
	return err
}
