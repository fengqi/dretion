package model

import (
	"fmt"
	"strings"

	"github.com/Masterminds/semver/v3"
)

// VersionStatus 版本状态
type VersionStatus int

const (
	StatusUnknown VersionStatus = iota
	StatusCurrent
	StatusOutdated
)

func (s VersionStatus) String() string {
	switch s {
	case StatusCurrent:
		return "current"
	case StatusOutdated:
		return "outdated"
	default:
		return "unknown"
	}
}

// CompareVersions 比较当前部署版本与最新版本。
// 只有最新版本严格大于当前版本才算「有更新」：官方最新版本抓取可能滞后，
// 当前版本反而更高时说明已经部署了更新的版本，视为已最新。
// 非 semver 格式（如 MinIO 的 RELEASE.2026-01-01T00-00-00Z）无法解析比较：
// 字符串相等视为已最新；不相等说明版本发生变化，视为有更新。
func CompareVersions(current, latest string) VersionStatus {
	if current == "" || latest == "" {
		return StatusUnknown
	}

	// 字符串相等先短路判定，避免非 semver 版本号解析失败被误判为「待确认」
	if CleanVersion(current) == CleanVersion(latest) {
		return StatusCurrent
	}

	cv, err := parseVersion(current)
	if err != nil {
		return StatusOutdated
	}
	lv, err := parseVersion(latest)
	if err != nil {
		return StatusOutdated
	}

	if lv.GreaterThan(cv) {
		return StatusOutdated
	}
	return StatusCurrent
}

func CleanVersion(v string) string {
	v = strings.TrimSpace(v)
	v = strings.TrimPrefix(v, "v")
	v = strings.TrimPrefix(v, "V")
	return v
}

func parseVersion(v string) (*semver.Version, error) {
	cleaned := CleanVersion(v)

	sv, err := semver.NewVersion(cleaned)
	if err != nil {
		vParts := strings.Split(cleaned, ".")
		for len(vParts) < 3 {
			vParts = append(vParts, "0")
		}
		cleaned = strings.Join(vParts[:3], ".")
		sv, err = semver.NewVersion(cleaned)
		if err != nil {
			return nil, fmt.Errorf("无效版本号: %s", v)
		}
	}
	return sv, nil
}
