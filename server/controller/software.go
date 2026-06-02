package controller

import (
	"crypto/sha1"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"strings"

	"github.com/fengqi/dretion/dao"
	"github.com/fengqi/dretion/model"
	"github.com/fengqi/dretion/service"
	"github.com/go-chi/chi/v5"
	"github.com/spf13/cast"
)

// agentShellTemplate 是 agent 脚本模板，嵌入时替换占位符
const agentShellTemplate = `#!/bin/sh
# dretion agent - DO NOT EDIT
set -e

SOFTWARE_ID=%s
SOFTWARE_NAME="%s"
TOKEN="%s"
ENDPOINT="%s"

# download helpers - use curl or wget
if command -v curl >/dev/null 2>&1; then
  _dl_O()   { curl -fsSL --connect-timeout 10 --max-time 30 -o "$1" -H "Authorization: Bearer $TOKEN" "$2"; }
  _dl_OD()  { curl -fsSL --connect-timeout 10 --max-time 30 -o "$1" -D "$2" -H "Authorization: Bearer $TOKEN" "$3"; }
  _dl_get() { curl -fsSL --connect-timeout 10 --max-time 30 -H "Authorization: Bearer $TOKEN" "$1"; }
  _dl_post(){ curl -fsSL --connect-timeout 10 --max-time 30 -X POST -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -d "$1" "$2" >/dev/null 2>&1; }
elif command -v wget >/dev/null 2>&1; then
  _dl_O()   { wget --connect-timeout=10 --timeout=30 --header="Authorization: Bearer $TOKEN" -O "$1" -q "$2"; }
  _dl_OD()  { wget --connect-timeout=10 --timeout=30 --header="Authorization: Bearer $TOKEN" -O "$1" -q -S "$3" 2>"$2"; }
  _dl_get() { wget --connect-timeout=10 --timeout=30 --header="Authorization: Bearer $TOKEN" -qO- "$1"; }
  _dl_post(){ wget --connect-timeout=10 --timeout=30 --header="Authorization: Bearer $TOKEN" --header="Content-Type: application/json" --post-data="$1" -qO- "$2" >/dev/null 2>&1; }
else
  echo "dretion: need curl or wget" >&2; exit 1
fi

# 1. Self-update
TMPF=$(mktemp) || TMPF=/tmp/dretion.sh
TMPF_H=$(mktemp) || TMPF_H=/tmp/dretion_headers
trap 'rm -f $TMPF $TMPF_H' EXIT
_dl_OD "$TMPF" "$TMPF_H" "$ENDPOINT/api/software/$SOFTWARE_ID/agent.sh"
EXPECTED=$(grep -i X-Checksum-Sha1 "$TMPF_H" 2>/dev/null | tr -d '\r' | awk '{print $2}')
ACTUAL=$(sha1sum "$TMPF" 2>/dev/null | awk '{print $1}')
rm -f "$TMPF_H"
if [ -n "$EXPECTED" ] && [ "$EXPECTED" = "$ACTUAL" ] && [ -s "$TMPF" ]; then
  # 避免循环重执行：当前文件已是相同内容则跳过
  CURRENT_SHA=$(sha1sum "$0" 2>/dev/null | awk '{print $1}')
  if [ "$EXPECTED" != "$CURRENT_SHA" ]; then
    cp "$TMPF" "$0"
    chmod +x "$0"
    exec "$0" "$@"
  fi
fi

# 2. Fetch command config
CFG=$(_dl_get "$ENDPOINT/api/software/$SOFTWARE_ID/agent-script" 2>/dev/null)
CMD=$(echo "$CFG" | grep -o '"command":"[^"]*"' | cut -d'"' -f4)
SRC=$(echo "$CFG" | grep -o '"output_source":"[^"]*"' | cut -d'"' -f4)
[ -z "$CMD" ] && { echo "dretion: invalid config"; exit 1; }

# 3. Ensure schedule matches frequency
FREQ=$(echo "$CFG" | grep -o '"report_frequency":"[^"]*"' | cut -d'"' -f4)
[ -z "$FREQ" ] && FREQ="daily"

case "$FREQ" in
  weekly)  SCHED_DIR="weekly";  SCHED_CAL="weekly";  SCHED_CRON="0 6 * * 0"   ;;
  monthly) SCHED_DIR="monthly"; SCHED_CAL="monthly"; SCHED_CRON="0 6 1 * *"  ;;
  *)       SCHED_DIR="daily";   SCHED_CAL="daily";   SCHED_CRON="0 6 * * *"  ;;
esac

detect_os() {
  if [ -f /etc/os-release ]; then
    . /etc/os-release; echo "$ID"
  elif [ -f /etc/redhat-release ]; then
    echo "centos"
  else
    echo "unknown"
  fi
}
OS=$(detect_os)
IS_ROOT() { [ "$(id -u)" -eq 0 ]; }
SUDO() { if IS_ROOT; then "$@"; else sudo "$@"; fi; }

case "$OS" in
  alpine)
    FOUND=""
    for d in daily weekly monthly; do
      if [ -f "/etc/periodic/$d/dretion-$SOFTWARE_ID" ]; then
        FOUND="$d"; break
      fi
    done
    if [ "$FOUND" != "$SCHED_DIR" ]; then
      SUDO cp "$0" "/etc/periodic/$SCHED_DIR/dretion-$SOFTWARE_ID"
      [ -n "$FOUND" ] && SUDO rm -f "/etc/periodic/$FOUND/dretion-$SOFTWARE_ID"
      echo "dretion: schedule updated to $FREQ (alpine)"
    fi
    ;;
  ubuntu|debian)
    if command -v systemctl >/dev/null 2>&1; then
      CUR=$(SUDO systemctl show "dretion-$SOFTWARE_ID.timer" -p OnCalendar 2>/dev/null | cut -d= -f2)
      if [ "$CUR" != "$SCHED_CAL" ]; then
        SUDO tee "/etc/systemd/system/dretion-$SOFTWARE_ID.timer" > /dev/null << TIMEREOF
[Unit]
Description=dretion agent timer - $SOFTWARE_NAME
[Timer]
OnCalendar=$SCHED_CAL
Persistent=true
[Install]
WantedBy=timers.target
TIMEREOF
        SUDO systemctl daemon-reload
        SUDO systemctl enable --now "dretion-$SOFTWARE_ID.timer"
        echo "dretion: schedule updated to $FREQ (systemd)"
      fi
    fi
    ;;
  centos|rhel|fedora|arch|*)
    CRONLINE=$(crontab -l 2>/dev/null | grep -F "$0" | head -1)
    NEED_UPDATE=true
    if [ -n "$CRONLINE" ]; then
      CUR_EXPR=$(echo "$CRONLINE" | awk '{print $1,$2,$3,$4,$5}')
      [ "$CUR_EXPR" = "$SCHED_CRON" ] && NEED_UPDATE=false
    fi
    if $NEED_UPDATE; then
      (crontab -l 2>/dev/null | grep -v -F "$0"; echo "$SCHED_CRON $0") | crontab -
      echo "dretion: schedule updated to $FREQ (crontab)"
    fi
    ;;
esac

# 4. Execute command
case "$SRC" in
  stdout) RAWO=$($CMD 2>/dev/null) ;;
  stderr) RAWO=$($CMD 2>&1 >/dev/null) ;;
  *)      RAWO=$($CMD 2>&1) ;;
esac
[ -z "$RAWO" ] && { echo "dretion: command output empty"; exit 1; }

# 5. Report raw_output
BODY=$(printf '{"raw_output":"%%s"}' "$(printf '%%s' "$RAWO" | sed 's/\\/\\\\/g; s/"/\\"/g')")
_dl_post "$BODY" "$ENDPOINT/api/software/$SOFTWARE_ID/report"
echo "dretion: $SOFTWARE_NAME reported"
`

// agentFullConfig 是 current_version_config 的完整结构
type agentFullConfig struct {
	Command      string `json:"command"`
	OutputSource string `json:"output_source"`
	ExtractMode  string `json:"extract_mode"`
	ExtractRegex string `json:"extract_regex"`
	ExtractPipe  string `json:"extract_pipe"`
}

// reportVersionRequest 是 report 接口的请求体
type reportVersionRequest struct {
	Version   string `json:"version"`
	RawOutput string `json:"raw_output"`
}

// extractTestRequest 是 extract-test 和 agent-script/test 的通用请求体
type extractTestRequest struct {
	RawOutput    string `json:"raw_output"`
	ExtractMode  string `json:"extract_mode"`
	ExtractRegex string `json:"extract_regex"`
	ExtractPipe  string `json:"extract_pipe"`
}

type SoftwareController struct {
	AdminToken string
}

func (c *SoftwareController) List(w http.ResponseWriter, r *http.Request) {
	q := r.URL.Query().Get("q")
	status := r.URL.Query().Get("status")

	page := 1
	if p := r.URL.Query().Get("page"); p != "" {
		if v, err := cast.ToIntE(p); err == nil && v > 0 {
			page = v
		}
	}

	pageSize := 10
	if ps := r.URL.Query().Get("page_size"); ps != "" {
		if v, err := cast.ToIntE(ps); err == nil && v > 0 {
			pageSize = v
		}
	} else if settings, err := dao.GetSettings(); err == nil && settings.PageSize > 0 {
		pageSize = settings.PageSize
	}

	list, total, err := dao.ListSoftware(q, status, page, pageSize)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}
	if list == nil {
		list = []model.Software{}
	}

	writeJSON(w, http.StatusOK, model.PaginatedSoftware{
		Items:    list,
		Total:    total,
		Page:     page,
		PageSize: pageSize,
	})
}

func (c *SoftwareController) Get(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	software, err := dao.GetSoftwareByID(id)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}
	if software == nil {
		writeError(w, http.StatusNotFound, "NOT_FOUND", "软件不存在")
		return
	}

	writeJSON(w, http.StatusOK, software)
}

func (c *SoftwareController) VersionHistory(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	list, err := dao.ListVersionHistoryBySoftwareID(id)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}
	if list == nil {
		list = []model.VersionHistory{}
	}

	writeJSON(w, http.StatusOK, list)
}

func (c *SoftwareController) Create(w http.ResponseWriter, r *http.Request) {
	var req model.Software
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	if strings.TrimSpace(req.Name) == "" {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "软件名称不能为空")
		return
	}
	if req.CheckType == "" {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "检测方式不能为空")
		return
	}
	if req.CurrentVersionType == "" {
		req.CurrentVersionType = "manual"
	}
	if req.CheckConfig == "" {
		req.CheckConfig = "{}"
	}

	id, err := dao.CreateSoftware(&req)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}

	software, _ := dao.GetSoftwareByID(id)
	writeJSON(w, http.StatusCreated, software)
}

func (c *SoftwareController) Update(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	body, err := io.ReadAll(r.Body)
	if err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	var rawFields map[string]interface{}
	if err := json.Unmarshal(body, &rawFields); err != nil {
		rawFields = nil
	}

	var req model.Software
	if err := json.Unmarshal(body, &req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	req.ID = id
	if strings.TrimSpace(req.Name) == "" {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "软件名称不能为空")
		return
	}
	if req.CheckType == "" {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "检测方式不能为空")
		return
	}

	// 保留未在请求中传递的字段
	existing, err := dao.GetSoftwareByID(id)
	if err != nil || existing == nil {
		writeError(w, http.StatusNotFound, "NOT_FOUND", "软件不存在")
		return
	}

	if _, ok := rawFields["current_version"]; !ok {
		req.CurrentVersion = existing.CurrentVersion
	}
	if _, ok := rawFields["current_version_config"]; !ok {
		req.CurrentVersionConfig = existing.CurrentVersionConfig
	}
	if _, ok := rawFields["website"]; !ok {
		req.Website = existing.Website
	}
	if _, ok := rawFields["current_version_type"]; !ok {
		req.CurrentVersionType = existing.CurrentVersionType
	}
	if _, ok := rawFields["check_config"]; !ok {
		req.CheckConfig = existing.CheckConfig
	}

	if err := dao.UpdateSoftware(&req); err != nil {
		if err.Error() == "软件不存在" {
			writeError(w, http.StatusNotFound, "NOT_FOUND", err.Error())
		} else {
			writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		}
		return
	}

	software, _ := dao.GetSoftwareByID(id)
	writeJSON(w, http.StatusOK, software)
}

func (c *SoftwareController) Delete(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	if err := dao.DeleteSoftware(id); err != nil {
		if err.Error() == "软件不存在" {
			writeError(w, http.StatusNotFound, "NOT_FOUND", err.Error())
		} else {
			writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		}
		return
	}

	writeJSON(w, http.StatusOK, map[string]string{"id": fmt.Sprintf("%d", id)})
}

func (c *SoftwareController) ReportVersion(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	var req reportVersionRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	software, err := dao.GetSoftwareByID(id)
	if err != nil || software == nil {
		writeError(w, http.StatusNotFound, "NOT_FOUND", "软件不存在")
		return
	}

	version := ""
	if req.Version != "" {
		version = req.Version
	} else if req.RawOutput != "" {
		version = strings.TrimSpace(req.RawOutput)
		if software.CurrentVersionConfig != "" {
			var cfg service.ExtractConfig
			if err := json.Unmarshal([]byte(software.CurrentVersionConfig), &cfg); err == nil {
				if v, err := service.ExtractVersion(req.RawOutput, cfg); err == nil {
					version = v
				}
			}
		}
	} else {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "缺少 version 或 raw_output")
		return
	}

	if err := dao.UpdateSoftwareCurrentVersion(id, version); err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}

	lastVh, _ := dao.GetLatestVersionHistory(id)
	if lastVh == nil || lastVh.Version != version {
		dao.CreateVersionHistory(&model.VersionHistory{
			SoftwareID: id,
			Version:    version,
			Source:     "agent",
		})
	}

	// agent 上报后通知推送：上报版本与已记录的 latest_version 不同时发送
	if version != "" && software.LatestVersion != "" && version != software.LatestVersion {
		settings, _ := dao.GetSettings()
		if settings != nil && settings.NotifyChannel != "" {
			service.SendSoftwareUpdateNotification(software.Name, version, software.LatestVersion, settings.NotifyChannel, settings.NotifyConfig)
		}
	}

	writeJSON(w, http.StatusOK, map[string]string{"version": version})
}

func (c *SoftwareController) AgentShell(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	software, err := dao.GetSoftwareByID(id)
	if err != nil || software == nil {
		writeError(w, http.StatusNotFound, "NOT_FOUND", "软件不存在")
		return
	}

	settings, err := dao.GetSettings()
	if err != nil {
		writeError(w, http.StatusInternalServerError, "INTERNAL_ERROR", err.Error())
		return
	}

	endpoint := settings.AgentEndpoint
	if endpoint == "" {
		endpoint = r.Header.Get("Origin")
	}

	script := fmt.Sprintf(agentShellTemplate,
		fmt.Sprintf("%d", software.ID),
		software.Name,
		c.AdminToken,
		endpoint,
	)

	checksum := fmt.Sprintf("%x", sha1.Sum([]byte(script)))
	w.Header().Set("X-Checksum-Sha1", checksum)
	w.Header().Set("Content-Type", "text/plain; charset=utf-8")
	w.WriteHeader(http.StatusOK)
	w.Write([]byte(script))
}

func (c *SoftwareController) AgentScript(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	software, err := dao.GetSoftwareByID(id)
	if err != nil || software == nil {
		writeError(w, http.StatusNotFound, "NOT_FOUND", "软件不存在")
		return
	}

	if software.CurrentVersionConfig == "" {
		writeError(w, http.StatusBadRequest, "NOT_AGENT", "该软件未配置为自动上报模式")
		return
	}

	var cfg agentFullConfig
	if err := json.Unmarshal([]byte(software.CurrentVersionConfig), &cfg); err != nil {
		writeError(w, http.StatusInternalServerError, "INVALID_CONFIG", "配置格式错误")
		return
	}

	settings, _ := dao.GetSettings()
	freq := "daily"
	if settings != nil && settings.AgentReportFrequency != "" {
		freq = settings.AgentReportFrequency
	}

	writeJSON(w, http.StatusOK, map[string]string{
		"command":          cfg.Command,
		"output_source":    cfg.OutputSource,
		"report_frequency": freq,
	})
}

func (c *SoftwareController) ExtractTest(w http.ResponseWriter, r *http.Request) {
	var req extractTestRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	result, err := service.ExtractVersion(req.RawOutput, service.ExtractConfig{
		Mode:  req.ExtractMode,
		Regex: req.ExtractRegex,
		Pipe:  req.ExtractPipe,
	})
	if err != nil {
		writeJSON(w, http.StatusOK, map[string]string{"error": err.Error()})
		return
	}

	writeJSON(w, http.StatusOK, map[string]string{"result": result})
}

func (c *SoftwareController) AgentScriptTest(w http.ResponseWriter, r *http.Request) {
	var req extractTestRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "请求格式无效")
		return
	}

	result, err := service.ExtractVersion(req.RawOutput, service.ExtractConfig{
		Mode:  req.ExtractMode,
		Regex: req.ExtractRegex,
		Pipe:  req.ExtractPipe,
	})
	if err != nil {
		writeJSON(w, http.StatusOK, map[string]string{"error": err.Error()})
		return
	}

	writeJSON(w, http.StatusOK, map[string]string{"result": result})
}

// installShellTemplate 是安装脚本模板
const installShellTemplate = `#!/bin/sh
# dretion agent install script
set -e

TOKEN="%s"
ENDPOINT="%s"
SOFTWARE_ID=%s
SOFTWARE_NAME="%s"
FREQUENCY="%s"

# download helper - use curl or wget
if command -v curl >/dev/null 2>&1; then
  _dl_O() { curl -fsSL --connect-timeout 10 --max-time 30 -o "$1" -H "Authorization: Bearer $TOKEN" "$2"; }
elif command -v wget >/dev/null 2>&1; then
  _dl_O() { wget --connect-timeout=10 --timeout=30 --header="Authorization: Bearer $TOKEN" -O "$1" -q "$2"; }
else
  echo "dretion: need curl or wget" >&2; exit 1
fi

IS_ROOT() { [ "$(id -u)" -eq 0 ]; }
SUDO() { if IS_ROOT; then "$@"; else sudo "$@"; fi; }

detect_os() {
  if [ -f /etc/os-release ]; then
    . /etc/os-release
    echo "$ID"
  elif [ -f /etc/redhat-release ]; then
    echo "centos"
  else
    echo "unknown"
  fi
}
OS=$(detect_os)

case "$FREQUENCY" in
  weekly)  PERIODIC_DIR="weekly";  SYSTEMD_CAL="weekly";  CRON_EXPR="0 6 * * 0"   ;;
  monthly) PERIODIC_DIR="monthly"; SYSTEMD_CAL="monthly"; CRON_EXPR="0 6 1 * *"  ;;
  *)       PERIODIC_DIR="daily";   SYSTEMD_CAL="daily";   CRON_EXPR="0 6 * * *"  ;;
esac

AGENT_FILE="$HOME/.local/bin/dretion.sh"
mkdir -p "$HOME/.local/bin"

_dl_O "$AGENT_FILE" "$ENDPOINT/api/software/$SOFTWARE_ID/agent.sh"
chmod +x "$AGENT_FILE"

case "$OS" in
  alpine)
    SUDO cp "$AGENT_FILE" "/etc/periodic/$PERIODIC_DIR/dretion-$SOFTWARE_ID"
    echo "alpine: /etc/periodic/$PERIODIC_DIR/ installed"
    ;;
  ubuntu|debian)
    SUDO tee "/etc/systemd/system/dretion-$SOFTWARE_ID.service" > /dev/null << UNITEOF
[Unit]
Description=dretion agent - $SOFTWARE_NAME
[Service]
Type=oneshot
ExecStart=$AGENT_FILE
User=$(whoami)
UNITEOF
    SUDO tee "/etc/systemd/system/dretion-$SOFTWARE_ID.timer" > /dev/null << TIMEREOF
[Unit]
Description=dretion agent timer - $SOFTWARE_NAME
[Timer]
OnCalendar=$SYSTEMD_CAL
Persistent=true
[Install]
WantedBy=timers.target
TIMEREOF
    SUDO systemctl daemon-reload
    SUDO systemctl enable --now "dretion-$SOFTWARE_ID.timer"
    echo "systemd timer installed"
    ;;
  centos|rhel|fedora|arch|*)
    (crontab -l 2>/dev/null | grep -v "$AGENT_FILE"; echo "$CRON_EXPR $AGENT_FILE") | crontab -
    echo "crontab added"
    ;;
esac
echo "dretion agent installed: $SOFTWARE_NAME ($OS)"
`

func requestScheme(r *http.Request) string {
	if proto := r.Header.Get("X-Forwarded-Proto"); proto != "" {
		return proto
	}
	if r.TLS != nil {
		return "https"
	}
	return "http"
}

func (c *SoftwareController) InstallScript(w http.ResponseWriter, r *http.Request) {
	id := cast.ToInt64(chi.URLParam(r, "id"))
	if id == 0 {
		writeError(w, http.StatusBadRequest, "BAD_REQUEST", "无效的 ID")
		return
	}

	software, err := dao.GetSoftwareByID(id)
	if err != nil || software == nil {
		writeError(w, http.StatusNotFound, "NOT_FOUND", "软件不存在")
		return
	}

	settings, _ := dao.GetSettings()

	endpoint := settings.AgentEndpoint
	if endpoint == "" {
		endpoint = fmt.Sprintf("%s://%s", requestScheme(r), r.Host)
	}

	freq := "daily"
	if settings != nil && settings.AgentReportFrequency != "" {
		freq = settings.AgentReportFrequency
	}

	script := fmt.Sprintf(installShellTemplate,
		c.AdminToken, endpoint, fmt.Sprintf("%d", id), software.Name, freq,
	)

	w.Header().Set("Content-Type", "text/plain; charset=utf-8")
	w.WriteHeader(http.StatusOK)
	w.Write([]byte(script))
}
