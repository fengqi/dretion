package dao

import (
	"database/sql"
	"errors"
	"fmt"

	"github.com/fengqi/dretion/model"
)

func ListSoftware(search string, status string, page int, pageSize int) ([]model.Software, int, error) {
	where := "1=1"
	args := []interface{}{}

	if search != "" {
		where += " AND name LIKE ?"
		args = append(args, "%"+search+"%")
	}

	switch status {
	case "outdated":
		where += " AND latest_version != '' AND current_version != '' AND current_version != latest_version"
	case "untracked":
		where += " AND current_version = ''"
	case "uptodate":
		where += " AND current_version != '' AND current_version = latest_version"
	}

	offset := (page - 1) * pageSize

	// total count
	var total int
	countQuery := fmt.Sprintf(`SELECT COUNT(*) FROM software_entries WHERE %s`, where)
	if err := GetDB().QueryRow(countQuery, args...).Scan(&total); err != nil {
		return nil, 0, fmt.Errorf("查询软件总数失败: %w", err)
	}

	query := fmt.Sprintf(`SELECT id, name, website, check_type, check_config,
		current_version, current_version_type, current_version_config,
		latest_version, last_checked_at, latest_found_at,
		enabled, created_at, updated_at
		FROM software_entries
		WHERE %s
		ORDER BY updated_at DESC
		LIMIT ? OFFSET ?`, where)

	queryArgs := append(args, pageSize, offset)
	rows, err := GetDB().Query(query, queryArgs...)
	if err != nil {
		return nil, 0, fmt.Errorf("查询软件列表失败: %w", err)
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
			&enabled, &s.CreatedAt, &s.UpdatedAt,
		); err != nil {
			return nil, 0, fmt.Errorf("扫描软件行失败: %w", err)
		}
		s.Enabled = enabled == 1
		list = append(list, s)
	}
	return list, total, rows.Err()
}

func GetSoftwareByID(id int64) (*model.Software, error) {
	query := `SELECT id, name, website, check_type, check_config,
		current_version, current_version_type, current_version_config,
		latest_version, last_checked_at, latest_found_at,
		enabled, created_at, updated_at
		FROM software_entries WHERE id = ?`

	var s model.Software
	var enabled int
	err := GetDB().QueryRow(query, id).Scan(
		&s.ID, &s.Name, &s.Website, &s.CheckType, &s.CheckConfig,
		&s.CurrentVersion, &s.CurrentVersionType, &s.CurrentVersionConfig,
		&s.LatestVersion, &s.LastCheckedAt, &s.LatestFoundAt,
		&enabled, &s.CreatedAt, &s.UpdatedAt,
	)
	if errors.Is(err, sql.ErrNoRows) {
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
		 latest_version, last_checked_at, latest_found_at,
		 enabled, created_at, updated_at)
		VALUES (?, ?, ?, ?, ?, ?, ?, '', '', '', ?, datetime('now', 'localtime'), datetime('now', 'localtime'))`

	enabled := 0
	if s.Enabled {
		enabled = 1
	}

	result, err := GetDB().Exec(query,
		s.Name, s.Website, s.CheckType, s.CheckConfig,
		s.CurrentVersion, s.CurrentVersionType, s.CurrentVersionConfig,
		enabled,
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
		enabled = ?, updated_at = datetime('now', 'localtime')
		WHERE id = ?`

	enabled := 0
	if s.Enabled {
		enabled = 1
	}

	result, err := GetDB().Exec(query,
		s.Name, s.Website, s.CheckType, s.CheckConfig,
		s.CurrentVersion, s.CurrentVersionType, s.CurrentVersionConfig,
		enabled, s.ID,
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
		enabled, created_at, updated_at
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
			&enabled, &s.CreatedAt, &s.UpdatedAt,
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
		`UPDATE software_entries SET latest_version = ?, latest_found_at = ?, updated_at = datetime('now', 'localtime') WHERE id = ?`,
		version, foundAt, id,
	)
	return err
}

func UpdateSoftwareCheckedAt(id int64, checkedAt string) error {
	_, err := GetDB().Exec(
		`UPDATE software_entries SET last_checked_at = ?, updated_at = datetime('now', 'localtime') WHERE id = ?`,
		checkedAt, id,
	)
	return err
}

func UpdateSoftwareCurrentVersion(id int64, version string) error {
	_, err := GetDB().Exec(
		`UPDATE software_entries SET current_version = ?, updated_at = datetime('now', 'localtime') WHERE id = ?`,
		version, id,
	)
	return err
}

func UpdateSoftwareEnabled(id int64, enabled bool) error {
	v := 0
	if enabled {
		v = 1
	}
	result, err := GetDB().Exec(
		`UPDATE software_entries SET enabled = ?, updated_at = datetime('now', 'localtime') WHERE id = ?`,
		v, id,
	)
	if err != nil {
		return err
	}
	rows, _ := result.RowsAffected()
	if rows == 0 {
		return fmt.Errorf("软件不存在")
	}
	return nil
}
