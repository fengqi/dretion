package dao

import (
	"database/sql"
	"errors"
	"fmt"

	"github.com/fengqi/dretion/model"
)

func CreateVersionHistory(vh *model.VersionHistory) (int64, error) {
	query := `INSERT INTO version_history (software_id, version, detected_at, source)
		VALUES (?, ?, datetime('now', 'localtime'), ?)`
	result, err := GetDB().Exec(query, vh.SoftwareID, vh.Version, vh.Source)
	if err != nil {
		return 0, fmt.Errorf("创建版本历史失败: %w", err)
	}
	return result.LastInsertId()
}

func ListVersionHistoryBySoftwareID(softwareID int64) ([]model.VersionHistory, error) {
	query := `SELECT id, software_id, version, detected_at, source
		FROM version_history WHERE software_id = ?
		ORDER BY detected_at DESC`

	rows, err := GetDB().Query(query, softwareID)
	if err != nil {
		return nil, fmt.Errorf("查询版本历史失败: %w", err)
	}
	defer rows.Close()

	var list []model.VersionHistory
	for rows.Next() {
		var vh model.VersionHistory
		if err := rows.Scan(&vh.ID, &vh.SoftwareID, &vh.Version, &vh.DetectedAt, &vh.Source); err != nil {
			return nil, fmt.Errorf("扫描版本历史行失败: %w", err)
		}
		list = append(list, vh)
	}
	return list, rows.Err()
}

func GetLatestVersionHistory(softwareID int64) (*model.VersionHistory, error) {
	query := `SELECT id, software_id, version, detected_at, source
		FROM version_history WHERE software_id = ?
		ORDER BY detected_at DESC LIMIT 1`

	var vh model.VersionHistory
	err := GetDB().QueryRow(query, softwareID).Scan(&vh.ID, &vh.SoftwareID, &vh.Version, &vh.DetectedAt, &vh.Source)
	if errors.Is(err, sql.ErrNoRows) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	return &vh, nil
}
