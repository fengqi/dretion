#!/bin/sh
# dretion agent - DO NOT EDIT

SOFTWARE_ID=%s
SOFTWARE_NAME="%s"
TOKEN="%s"
ENDPOINT="%s"
AGENT_FILE="$HOME/.local/bin/dretion.sh"

# download helpers - use curl or wget
if command -v curl >/dev/null 2>&1; then
  _dl_O()   { curl -fsSL --connect-timeout 10 --max-time 30 -o "$1" -H "Authorization: Bearer $TOKEN" "$2"; }
  _dl_OD()  { curl -fsSL --connect-timeout 10 --max-time 30 -o "$1" -D "$2" -H "Authorization: Bearer $TOKEN" "$3"; }
  _dl_get() { curl -fsSL --connect-timeout 10 --max-time 30 -H "Authorization: Bearer $TOKEN" "$1"; }
  _dl_post(){ curl -fsSL --connect-timeout 10 --max-time 30 -X POST -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -d "$1" "$2" >/dev/null 2>&1; }
  # 拉配置用：body 写入 $1，stdout 输出 HTTP 状态码（不带 -f，404 时也能拿到状态）
  _dl_cfg() { curl -sSL --connect-timeout 10 --max-time 30 -o "$1" -w '%%{http_code}' -H "Authorization: Bearer $TOKEN" "$2"; }
elif command -v wget >/dev/null 2>&1; then
  _dl_O()   { wget --connect-timeout=10 --timeout=30 --header="Authorization: Bearer $TOKEN" -O "$1" -q "$2"; }
  _dl_OD()  { wget --connect-timeout=10 --timeout=30 --header="Authorization: Bearer $TOKEN" -O "$1" -q -S "$3" 2>"$2"; }
  _dl_get() { wget --connect-timeout=10 --timeout=30 --header="Authorization: Bearer $TOKEN" -qO- "$1"; }
  _dl_post(){ wget --connect-timeout=10 --timeout=30 --header="Authorization: Bearer $TOKEN" --header="Content-Type: application/json" --post-data="$1" -qO- "$2" >/dev/null 2>&1; }
  # 拉配置用：body 写入 $1，stdout 输出 HTTP 状态码（从 -S 的 stderr 里解析最后一条状态行）
  _dl_cfg() {
    _cfg_st=$(mktemp) || _cfg_st=/tmp/dretion_cfg_st
    wget --connect-timeout=10 --timeout=30 --header="Authorization: Bearer $TOKEN" -O "$1" -q -S "$2" 2>"$_cfg_st"
    grep -o 'HTTP/[0-9.]* [0-9][0-9][0-9]' "$_cfg_st" | tail -1 | cut -d' ' -f2
    rm -f "$_cfg_st"
  }
else
  echo "dretion: need curl or wget" >&2; exit 1
fi

# base64 encoding helper - try base64 command, fallback to openssl, then sed
# shellcheck disable=SC2182
if command -v base64 >/dev/null 2>&1; then
  _b64_encode() { printf '%%s' "$1" | base64 -w0 2>/dev/null || printf '%%s' "$1" | base64; }
  B64_TYPE=base64
elif command -v openssl >/dev/null 2>&1; then
  _b64_encode() { printf '%%s' "$1" | openssl base64 -A 2>/dev/null || printf '%%s' "$1" | openssl enc -base64 | tr -d '\n'; }
  B64_TYPE=base64
else
  # fallback: manual JSON escaping (handles basic cases)
  _b64_encode() { printf '%%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }
  B64_TYPE=raw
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
# 复用 TMPF 存放配置 body（trap 会在退出时清理）
CFG_ST=$(_dl_cfg "$TMPF" "$ENDPOINT/api/software/$SOFTWARE_ID/agent-script" 2>/dev/null)
CFG=$(cat "$TMPF" 2>/dev/null)
if [ "$CFG_ST" = "404" ]; then
  echo "dretion: software '$SOFTWARE_NAME' (id=$SOFTWARE_ID) not found on server, likely deleted; consider uninstalling the agent"
  exit 1
fi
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
    LINK="/etc/periodic/$SCHED_DIR/dretion-$SOFTWARE_ID"
    # 兼容历史版本：软链和普通文件都算存在
    FOUND=""
    for d in daily weekly monthly; do
      if [ -e "/etc/periodic/$d/dretion-$SOFTWARE_ID" ]; then
        FOUND="$d"; break
      fi
    done
    # 需要更新：频率切换，或旧版是普通文件而非软链（顺带迁移到软链方案）
    if [ "$FOUND" != "$SCHED_DIR" ] || [ ! -L "$LINK" ]; then
      SUDO mkdir -p "/etc/periodic/$SCHED_DIR"
      SUDO ln -sf "$AGENT_FILE" "$LINK"
      [ -n "$FOUND" ] && [ "$FOUND" != "$SCHED_DIR" ] && SUDO rm -f "/etc/periodic/$FOUND/dretion-$SOFTWARE_ID"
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
        (crontab -l 2>/dev/null | grep -v -F "$0") | crontab - 2>/dev/null || true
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
# 用 sh -c 执行命令字符串，避免 $CMD 无引号时被 word splitting 拆错参数
# （命令含空格路径、带引号参数时会出问题）
case "$SRC" in
  stdout) RAWO=$(sh -c "$CMD" 2>/dev/null) ;;
  stderr) RAWO=$(sh -c "$CMD" 2>&1 >/dev/null) ;;
  *)      RAWO=$(sh -c "$CMD" 2>&1) ;;
esac
[ -z "$RAWO" ] && { echo "dretion: command output empty"; exit 1; }

# 5. Report raw_output (base64 encoded to avoid JSON escaping issues)
RAW_B64=$(_b64_encode "$RAWO")
# shellcheck disable=SC2182
if [ "$B64_TYPE" = "base64" ]; then
  BODY=$(printf '{"raw_output_base64":"%%s"}' "$RAW_B64")
else
  BODY=$(printf '{"raw_output":"%%s"}' "$RAW_B64")
fi
_dl_post "$BODY" "$ENDPOINT/api/software/$SOFTWARE_ID/report"
echo "dretion: $SOFTWARE_NAME reported"
