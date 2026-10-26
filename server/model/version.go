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
func CompareVersions(current, latest string) VersionStatus {
	if current == "" {
		return StatusUnknown
	}
	if latest == "" {
		return StatusUnknown
	}

	cv, err := parseVersion(current)
	if err != nil {
		return StatusUnknown
	}
	lv, err := parseVersion(latest)
	if err != nil {
		return StatusUnknown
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
