package service

import (
	"fmt"
	"strings"

	"github.com/Masterminds/semver/v3"
)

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
