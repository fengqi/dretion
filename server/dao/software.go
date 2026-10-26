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

	query := fmt.Sprintf(`SELECT id, name, website, check_type, check_config,
		current_version, current_version_type, current_version_config,
		latest_version, last_checked_at, latest_found_at,
		enabled, created_at, updated_at
		FROM software_entries
		WHERE %s
		ORDER BY updated_at DESC`, where)

	rows, err := GetDB().Query(query, args...)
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
		s.Status = model.CompareVersions(s.CurrentVersion, s.LatestVersion).String()
		list = append(list, s)
	}
	if err := rows.Err(); err != nil {
		return nil, 0, err
	}

	// 版本状态要按 semver 语义比较（当前版本可能高于最新版本），SQL 的字符串比对会误判，
	// 因此在 Go 层过滤后再分页。
	if wanted, ok := statusFilter(status); ok {
		filtered := make([]model.Software, 0, len(list))
		for _, s := range list {
			if s.Status == wanted {
				filtered = append(filtered, s)
			}
		}
		list = filtered
	}

	total := len(list)

	start := (page - 1) * pageSize
	if start > total {
		start = total
	}
	end := start + pageSize
	if end > total {
		end = total
	}
	return list[start:end], total, nil
}

// statusFilter 把列表筛选参数映射为 VersionStatus 的字符串值
func statusFilter(status string) (string, bool) {
	switch status {
	case "outdated":
		return model.StatusOutdated.String(), true
	case "uptodate":
		return model.StatusCurrent.String(), true
	case "untracked":
		return model.StatusUnknown.String(), true
	}
	return "", false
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
	s.Status = model.CompareVersions(s.CurrentVersion, s.LatestVersion).String()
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
