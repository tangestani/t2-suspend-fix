#!/usr/bin/env bash
set -euo pipefail

SERVICE_NAME="t2-suspend-fix.service"
SCRIPT_NAME="t2-suspend-fix"
INSTALL_SCRIPT="/usr/local/sbin/${SCRIPT_NAME}"
INSTALL_SERVICE="/etc/systemd/system/${SERVICE_NAME}"

if [[ ${EUID} -ne 0 ]]; then
  exec sudo bash "$0" "$@"
fi

backup_dir="/var/backups/t2-suspend-fix/uninstall-$(date +%Y%m%d-%H%M%S)"
made_backup=0
mkdir -p "$backup_dir"

backup_if_exists() {
  local path="$1"
  local name="$2"
  if [[ -e "$path" ]]; then
    cp -a "$path" "$backup_dir/$name"
    made_backup=1
  fi
}

backup_if_exists "$INSTALL_SCRIPT" "$SCRIPT_NAME"
backup_if_exists "$INSTALL_SERVICE" "$SERVICE_NAME"

if [[ $made_backup -eq 0 ]]; then
  rmdir "$backup_dir"
else
  echo "Backed up current install to: $backup_dir"
fi

systemctl disable "$SERVICE_NAME" >/dev/null 2>&1 || true
rm -f "$INSTALL_SCRIPT" "$INSTALL_SERVICE"
systemctl daemon-reload
systemctl reset-failed "$SERVICE_NAME" >/dev/null 2>&1 || true

echo "Removed $SCRIPT_NAME and $SERVICE_NAME."
