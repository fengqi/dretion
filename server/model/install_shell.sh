#!/bin/sh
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
    SUDO mkdir -p "/etc/periodic/$PERIODIC_DIR"
    # 软链指向 ~/.local/bin/dretion.sh，自更新只需更新一份文件
    SUDO ln -sf "$AGENT_FILE" "/etc/periodic/$PERIODIC_DIR/dretion-$SOFTWARE_ID"
    echo "alpine: /etc/periodic/$PERIODIC_DIR/ installed (symlink)"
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
